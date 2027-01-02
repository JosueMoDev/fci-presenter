import AppKit
import Core

private final class TargetOption: AppButton {
  init(output: Output?, isChosen: Bool, isTurningOn: Bool, onChoose: @escaping () -> Void) {
    let label: String
    if let output = output {
      label = output.hasOperator && isTurningOn ? "\(output.name) · ventana pequeña" : output.name
    } else {
      label = "Todas las pantallas"
    }
    super.init(label, kind: .outlined, icon: output.map(deviceIconOf) ?? .live, onPress: onChoose)
    look = { palette in
      var look = ButtonLook.of(.outlined, palette)
      look.background = isChosen ? palette.accentSurface : palette.raised
      look.foreground = palette.text
      look.border = isChosen ? palette.accent : palette.border
      look.borderWidth = isChosen ? 2 : 1
      look.height = Spacing.tallControlHeight
      look.padding = 14
      look.iconSize = 22
      look.alignsLeft = true
      return look
    }
    if isChosen {
      let check = IconView(.check, size: 22) { $0.accent }
      check.translatesAutoresizingMaskIntoConstraints = false
      addSubview(check)
      NSLayoutConstraint.activate([
        check.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14), check.centerYAnchor.constraint(equalTo: centerYAnchor),
      ])
    }
    setAccessibilityIdentifier("target-\(output?.id ?? "all")")
    setAccessibilityRole(.radioButton)
    setAccessibilityValue(isChosen ? 1 : 0)
  }

  required init?(coder: NSCoder) { nil }
}

private final class ProjectToChoice {
  private let context: AppContext
  private let isTurningOn: Bool
  private let list = FlippedView()
  private var chosenId: String??
  private var lostName: String?
  private var before: [Output]
  private var subscription: Subscription?
  let confirm: AppButton
  var onConfirm: ((ProjectionTarget) -> Void)?

  init(context: AppContext, isTurningOn: Bool) {
    self.context = context
    self.isTurningOn = isTurningOn
    confirm = AppButton(isTurningOn ? "Encender y proyectar" : "Proyectar", kind: .filled)
    before = []
    list.translatesAutoresizingMaskIntoConstraints = false
    before = offered(context.outputs.state)
    confirm.onPress = { [weak self] in self?.confirmChoice() }
    subscription = context.outputs.store.observeChanges { [weak self] state in self?.outputsChanged(state) }
    render()
  }

  var view: NSView { list }

  private func offered(_ state: OutputsState) -> [Output] { isTurningOn ? state.connected : state.projecting }

  private var outputs: [Output] { offered(context.outputs.state) }

  private func options(_ outputs: [Output]) -> [Output?] {
    (!isTurningOn || outputs.count > 1 ? [nil] : []) + outputs.map { Optional($0) }
  }

  private func chosenIn(_ outputs: [Output]) -> String? {
    if let chosen = chosenId { return chosen }
    return isTurningOn && outputs.count == 1 ? outputs.first?.id : nil
  }

  var canConfirm: Bool { lostName == nil && !options(outputs).isEmpty }

  func move(_ step: Int) {
    let ids = options(outputs).map { $0?.id }
    guard !ids.isEmpty else { return }
    let current = chosenIn(outputs)
    let index = (ids.firstIndex { $0 == current } ?? -1) + step
    choose(ids[min(max(index, 0), ids.count - 1)])
  }

  private func choose(_ outputId: String?) {
    chosenId = .some(outputId)
    lostName = nil
    render()
  }

  private func outputsChanged(_ state: OutputsState) {
    let previous = before
    before = offered(state)
    if let chosen = chosenIn(previous), !before.contains(where: { $0.id == chosen }) {
      chosenId = nil
      lostName = previous.first { $0.id == chosen }?.name ?? "La pantalla elegida"
    }
    render()
  }

  func confirmChoice() {
    guard canConfirm else { return }
    onConfirm?(ProjectionTarget(outputId: chosenIn(outputs)))
  }

  private func render() {
    let outputs = self.outputs
    let chosen = chosenIn(outputs)
    var rows: [NSView] = options(outputs).map { output in
      TargetOption(output: output, isChosen: output?.id == chosen && (lostName == nil || !isTurningOn), isTurningOn: isTurningOn) {
        [weak self] in self?.choose(output?.id)
      }
    }
    if let name = lostName {
      let notice = AppLabel(
        "«\(name)» \(isTurningOn ? "se desconectó" : "ya no está proyectando"). Elige de nuevo dónde proyectar.", font: AppFont.body,
        lines: 0)
      NSAccessibility.post(
        element: notice, notification: .announcementRequested,
        userInfo: [.announcement: notice.stringValue, .priority: NSAccessibilityPriorityLevel.high.rawValue])
      rows.append(notice)
    }
    list.removeAllSubviews()
    _ = list.pin(stretchedColumn(rows, spacing: Spacing.small))
    confirm.isEnabled = canConfirm
  }
}

public func askWhereToProject(in window: NSWindow?, context: AppContext, title: String, isTurningOn: Bool) -> Deferred<ProjectionTarget?> {
  Deferred { finish in
    let choice = ProjectToChoice(context: context, isTurningOn: isTurningOn)
    var sheet: QuestionSheet?
    var answered = false
    let answer = { (target: ProjectionTarget?) in
      guard !answered else { return }
      answered = true
      _ = choice
      sheet?.close { finish(.success(target)) }
      sheet = nil
    }
    let cancel = AppButton("Cancelar", kind: .outlined) { answer(nil) }
    choice.onConfirm = { answer($0) }
    let created = QuestionSheet(
      icon: isTurningOn ? .power : .screenPlay, title: isTurningOn ? "¿En qué pantalla?" : "Proyectar en…", detail: title,
      content: choice.view, actions: [cancel, choice.confirm])
    created.onCancel = { answer(nil) }
    created.setAccessibilityIdentifier("project-to")
    created.onKey = { [weak created] event in
      guard KeyboardState.hasNoModifier(event) else { return false }
      switch event.keyCode {
      case KeyCode.down: choice.move(1)
      case KeyCode.up: choice.move(-1)
      case KeyCode.enter where !(created?.firstResponder is NSButton), KeyCode.numpadEnter where !(created?.firstResponder is NSButton):
        if !event.isARepeat { choice.confirmChoice() }
      default: return false
      }
      return true
    }
    sheet = created
    created.present(over: window, palette: (window as? PaletteHost)?.palette ?? .dark)
  }
}
