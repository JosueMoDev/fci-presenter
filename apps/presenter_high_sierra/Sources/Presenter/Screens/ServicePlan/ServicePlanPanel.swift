import AppKit
import Core

private func divider() -> NSView { BoxView { BoxLook(fill: $0.border) }.fixed(height: 1) }

public final class ServiceHeader: LiveView {
  private let context: AppContext
  private let title = AppLabel("", font: AppFont.semibold(16))
  private let buttons = FlippedView()
  private let failure = AppLabel("No se pudo guardar o abrir el servicio.", font: AppFont.body, lines: 0)
  private var shownKey: String?

  public init(context: AppContext) {
    self.context = context
    super.init(frame: .zero)
    title.setAccessibilityRole(.staticText)
    buttons.translatesAutoresizingMaskIntoConstraints = false
    let top = row([title, spacer(), buttons], spacing: Spacing.small)
    _ = pin(stretchedColumn([top, failure], spacing: Spacing.small), Insets.symmetric(horizontal: Spacing.large, vertical: 14))
    watch(context.servicePlan.store) { [weak self] state in self?.show(state) }
  }

  public required init?(coder: NSCoder) { nil }

  private func show(_ state: ServicePlanState) {
    title.setText(serviceTitle(context.ports.now()))
    failure.isHidden = !state.hasFailed
    let key = "\(state.plan.canRecover)|\(state.plan.isEmpty)|\(state.items.count)"
    guard key != shownKey else { return }
    shownKey = key
    buttons.removeAllSubviews()
    var parts: [NSView] = []
    if state.plan.canRecover {
      parts.append(AppButton("Recuperar el anterior", kind: .text) { [weak self] in _ = self?.context.servicePlan.recover() })
    }
    let finish = AppButton("Finalizar servicio", kind: .outlined) { [weak self] in self?.finish() }
    finish.isEnabled = !state.plan.isEmpty
    parts.append(finish)
    _ = buttons.pin(row(parts, spacing: Spacing.small))
  }

  private func finish() {
    let count = context.servicePlan.state.items.count
    askConfirmation(
      in: window, icon: .doneAll, title: "¿Finalizar el servicio?",
      message: "Se vaciará Mi servicio (\(count)), con sus anuncios. Las canciones siguen en la biblioteca y en pantalla queda solo el fondo.\n\nPodrás recuperarlo hasta que finalices otro servicio.",
      confirmLabel: "Finalizar"
    ).onValue { [weak self] isConfirmed in
      guard isConfirmed, let self = self, self.window != nil else { return }
      _ = self.context.servicePlan.finish()
    }
  }
}

private final class StepCircle: NSView, PaletteObserver {
  static let size: CGFloat = 36
  private let number: Int
  private let isActive: Bool
  private let isReady: Bool
  private let label: AppLabel
  private let check = IconView(.check, size: 16, color: { $0.accent })

  init(number: Int, isActive: Bool, isReady: Bool) {
    self.number = number
    self.isActive = isActive
    self.isReady = isReady
    label = AppLabel("\(number)", font: AppFont.semibold(14), color: { isActive ? $0.onAccent : $0.mutedText })
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    let showsCheck = isReady && !isActive
    label.isHidden = showsCheck
    check.isHidden = !showsCheck
    addSubview(label)
    addSubview(check)
    NSLayoutConstraint.activate([
      widthAnchor.constraint(equalToConstant: StepCircle.size), heightAnchor.constraint(equalToConstant: StepCircle.size),
      label.centerXAnchor.constraint(equalTo: centerXAnchor), label.centerYAnchor.constraint(equalTo: centerYAnchor),
      check.centerXAnchor.constraint(equalTo: centerXAnchor), check.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
  }

  required init?(coder: NSCoder) { nil }

  func paletteDidChange() { needsDisplay = true }

  override func draw(_ dirtyRect: NSRect) {
    let circle = NSBezierPath(ovalIn: bounds.insetBy(dx: 1, dy: 1))
    let fill = isActive ? palette.accent : isReady ? palette.accentSurface : nil
    if let fill = fill {
      fill.setFill()
      circle.fill()
    }
    (isActive || isReady ? palette.accent : palette.fieldBorder).setStroke()
    circle.lineWidth = 2
    circle.stroke()
  }
}

private final class StepButton: NSControl {
  private let onPress: () -> Void

  init(step: ServiceStep, isActive: Bool, isReady: Bool, isPreviousReady: Bool, onPress: @escaping () -> Void) {
    self.onPress = onPress
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    setAccessibilityIdentifier("service-step-\(step)")
    setAccessibilityElement(true)
    setAccessibilityRole(.button)
    setAccessibilitySelected(isActive)
    let count = ServiceStep.allCases.count
    let description = ["Paso \(step.number) de \(count): \(step.label)", isReady ? "listo" : "pendiente", isActive ? "paso actual" : nil]
    setAccessibilityLabel(description.compactMap { $0 }.joined(separator: ", "))
    let before = StepButton.line(isVisible: step != ServiceStep.allCases.first, isReady: isPreviousReady)
    let after = StepButton.line(isVisible: step != ServiceStep.allCases.last, isReady: isReady)
    let circleRow = NSStackView(views: [before, StepCircle(number: step.number, isActive: isActive, isReady: isReady), after])
    circleRow.spacing = Spacing.small
    circleRow.translatesAutoresizingMaskIntoConstraints = false
    before.widthAnchor.constraint(equalTo: after.widthAnchor).isActive = true
    let label = AppLabel(
      step.label, font: isActive ? AppFont.semibold(14) : AppFont.body, color: { isActive ? $0.text : $0.mutedText }, lines: 2)
    label.alignment = .center
    label.lineBreakMode = .byTruncatingTail
    label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    let body = stretchedColumn([circleRow, label], spacing: 6)
    body.setAccessibilityElement(false)
    _ = pin(body, Insets.symmetric(horizontal: 0, vertical: Spacing.small))
  }

  required init?(coder: NSCoder) { nil }

  private static func line(isVisible: Bool, isReady: Bool) -> NSView {
    let line = BoxView { isVisible ? BoxLook(fill: isReady ? $0.accent : $0.border) : BoxLook() }
    line.translatesAutoresizingMaskIntoConstraints = false
    line.heightAnchor.constraint(equalToConstant: 2).isActive = true
    return line
  }

  override var acceptsFirstResponder: Bool { true }

  override var canBecomeKeyView: Bool { true }

  override func mouseDown(with event: NSEvent) {}

  override func mouseUp(with event: NSEvent) {
    if bounds.contains(convert(event.locationInWindow, from: nil)) { onPress() }
  }

  override func keyDown(with event: NSEvent) {
    if [KeyCode.enter, KeyCode.numpadEnter, KeyCode.space].contains(event.keyCode) && KeyboardState.hasNoModifier(event) {
      if !event.isARepeat { onPress() }
      return
    }
    super.keyDown(with: event)
  }

  override func accessibilityPerformPress() -> Bool {
    onPress()
    return true
  }
}

public final class ServiceStepper: LiveView {
  private let context: AppContext
  private var shownKey: String?

  public init(context: AppContext) {
    self.context = context
    super.init(frame: .zero)
    let refresh: () -> Void = { [weak self] in self?.refresh() }
    onChange(context.steps.store, refresh)
    onChange(context.servicePlan.store, refresh)
    refresh()
  }

  public required init?(coder: NSCoder) { nil }

  private func refresh() {
    let active = context.steps.step
    let plan = context.servicePlan.state.plan
    let steps = ServiceStep.allCases
    let key = "\(active)|" + steps.map { "\(plan.isReady($0))" }.joined(separator: ",")
    guard key != shownKey else { return }
    shownKey = key
    removeAllSubviews()
    let buttons: [NSView] = steps.enumerated().map { index, step in
      StepButton(
        step: step, isActive: step == active, isReady: plan.isReady(step),
        isPreviousReady: index > 0 && plan.isReady(steps[index - 1])
      ) { [weak self] in self?.context.steps.step = step }
    }
    let line = NSStackView(views: buttons)
    line.distribution = .fillEqually
    line.alignment = .top
    line.spacing = 0
    line.translatesAutoresizingMaskIntoConstraints = false
    _ = pin(line, Insets.symmetric(horizontal: Spacing.small, vertical: 10))
  }
}

public final class ServiceFooter: LiveView {
  private static let buttonWidth: CGFloat = 120

  public init(context: AppContext) {
    super.init(frame: .zero)
    let steps = context.steps
    let back = AppButton("Atrás", kind: .outlined) { [weak steps] in steps?.move(-1) }
    back.setAccessibilityIdentifier("service-back")
    let next = AppButton("Siguiente", kind: .filled) { [weak steps] in steps?.move(1) }
    next.look = { palette in
      var look = ButtonLook.of(.filled, palette)
      look.font = AppFont.semibold(14)
      return look
    }
    next.setAccessibilityIdentifier("service-next")
    let nextHolder = FlippedView()
    nextHolder.translatesAutoresizingMaskIntoConstraints = false
    _ = nextHolder.pin(next)
    let label = AppLabel("", font: AppFont.body, color: { $0.mutedText })
    label.alignment = .center
    let middle = FlippedView()
    middle.translatesAutoresizingMaskIntoConstraints = false
    _ = middle.pin(label)
    _ = pin(
      row([back.fixed(width: ServiceFooter.buttonWidth), middle, nextHolder.fixed(width: ServiceFooter.buttonWidth)], spacing: 0),
      Insets.symmetric(horizontal: Spacing.large, vertical: 12))
    watch(steps.store) { step in
      back.isEnabled = step != ServiceStep.allCases.first
      next.isHidden = step == ServiceStep.allCases.last
      label.setText("Paso \(step.number) de \(ServiceStep.allCases.count)")
    }
  }

  public required init?(coder: NSCoder) { nil }
}

public final class ServicePlanPanel: LiveView {
  private static let minContentHeight: CGFloat = 400
  private static let minHeightWithFixedTop: CGFloat = 360

  private let context: AppContext
  private let top: NSView
  private let fixedHolder = FlippedView()
  private let scrolledTopHolder = FlippedView()
  private let contentHolder = FlippedView()
  private let scroll: NSScrollView
  private var stepView: (NSView & ServiceStepView)?
  private var shownStep: ServiceStep?
  private var offsets: [ServiceStep: CGFloat] = [:]
  private var hasFixedTop: Bool?

  public init(context: AppContext) {
    self.context = context
    top = stretchedColumn([ServiceHeader(context: context), divider(), ServiceStepper(context: context), divider()])
    fixedHolder.translatesAutoresizingMaskIntoConstraints = false
    scrolledTopHolder.translatesAutoresizingMaskIntoConstraints = false
    contentHolder.translatesAutoresizingMaskIntoConstraints = false
    scroll = visibleScroll(stretchedColumn([scrolledTopHolder, contentHolder]))
    super.init(frame: .zero)
    scroll.heightAnchor.constraint(greaterThanOrEqualToConstant: ServicePlanPanel.minContentHeight).withPriority(.defaultHigh).isActive = true
    if let document = scroll.documentView {
      scroll.heightAnchor.constraint(equalTo: document.heightAnchor).withPriority(NSLayoutConstraint.Priority(rawValue: 260)).isActive = true
    }
    _ = pin(stretchedColumn([fixedHolder, scroll, divider(), ServiceFooter(context: context)]))
    placeTop(fixed: true)
    watch(context.steps.store) { [weak self] step in self?.show(step) }
  }

  public required init?(coder: NSCoder) { nil }

  public var searchTarget: NSView? { stepView?.searchTarget }

  public var availableHeight: CGFloat? { didSet { needsLayout = true } }

  public override func layout() {
    super.layout()
    placeTop(fixed: (availableHeight ?? bounds.height) >= ServicePlanPanel.minHeightWithFixedTop)
  }

  private func placeTop(fixed: Bool) {
    guard fixed != hasFixedTop else { return }
    hasFixedTop = fixed
    top.removeFromSuperview()
    fixedHolder.removeAllSubviews()
    scrolledTopHolder.removeAllSubviews()
    _ = (fixed ? fixedHolder : scrolledTopHolder).pin(top)
    fixedHolder.isHidden = !fixed
    scrolledTopHolder.isHidden = fixed
  }

  private func show(_ step: ServiceStep) {
    guard step != shownStep else { return }
    if let shown = shownStep { offsets[shown] = scroll.contentView.bounds.minY }
    shownStep = step
    contentHolder.removeAllSubviews()
    let view = makeStep(step)
    stepView = view
    let parts: [NSView] = step == .sermon ? [view] : [stepHeading(step), view]
    _ = contentHolder.pin(stretchedColumn(parts, spacing: Spacing.large), Insets.all(Spacing.large))
    let offset = offsets[step] ?? 0
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      self.layoutSubtreeIfNeeded()
      let maxOffset = max(0, (self.scroll.documentView?.frame.height ?? 0) - self.scroll.contentView.bounds.height)
      self.scroll.contentView.scroll(to: NSPoint(x: 0, y: min(offset, maxOffset)))
      self.scroll.reflectScrolledClipView(self.scroll.contentView)
    }
  }

  private func makeStep(_ step: ServiceStep) -> NSView & ServiceStepView {
    switch step {
    case .welcome: return WelcomeStepView(context: context)
    case .reading: return ReadingStepView(context: context)
    case .music: return MusicStepView(context: context)
    case .sermon: return SermonStepView(context: context)
    case .announcements: return AnnouncementsStepView(context: context)
    case .files: return FilesStepView(context: context)
    }
  }
}

public func askToFinish(in window: NSWindow?, hasOutputs: Bool) -> Deferred<CloseChoice> {
  Deferred { finish in
    let reopening = "Si finalizas, la próxima vez la app empieza limpia. Si no, sigue donde te quedaste."
    let outputs = "Hay pantallas de proyección abiertas. Si cierras, dejan de mostrar el contenido."
    var sheet: QuestionSheet?
    var answered = false
    let answer = { (choice: CloseChoice) in
      guard !answered else { return }
      answered = true
      sheet?.close { finish(.success(choice)) }
      sheet = nil
    }
    let cancel = AppButton("Cancelar", kind: .outlined) { answer(.cancel) }
    let close = AppButton("Cerrar sin finalizar", kind: .outlined) { answer(.close) }
    let finishAndClose = AppButton("Finalizar y cerrar", kind: .filled) { answer(.finishAndClose) }
    let created = QuestionSheet(
      icon: .doneAll, title: "¿Finalizar el servicio?", content: messageBox(hasOutputs ? "\(reopening)\n\n\(outputs)" : reopening),
      actions: [cancel, close, finishAndClose])
    created.onCancel = { answer(.cancel) }
    sheet = created
    created.present(over: window, palette: (window as? PaletteHost)?.palette ?? .dark)
    created.initialFirstResponder = cancel
    _ = created.makeFirstResponder(cancel)
  }
}
