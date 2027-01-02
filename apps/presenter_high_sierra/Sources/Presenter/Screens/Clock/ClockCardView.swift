import AppKit
import Core

public enum ClockLabels {
  case all, selected, none
}

public final class ClockCardView: LiveView {
  private static let minWidthRunning: CGFloat = 620
  private static let minWidthIdle: CGFloat = 512
  private static let extraWidth: CGFloat = 56
  private static let timeSize: CGFloat = 32

  private let screen: Screen
  public var isCompact = false { didSet { if isCompact != oldValue { rebuild() } } }
  private let card = BoxView.panelCard()
  private let ruler = ClockRuler()
  private var lastKey = ""

  public init(screen: Screen) {
    self.screen = screen
    super.init(frame: .zero)
    _ = pin(card)
    let refresh: () -> Void = { [weak self] in self?.rebuild() }
    onChange(screen.context.clock.store, refresh)
    onChange(screen.context.settings.store, refresh)
    onChange(screen.context.outputs.store, refresh)
    onChange(screen.context.projection.store, refresh)
  }

  public required init?(coder: NSCoder) { nil }

  public override func layout() {
    super.layout()
    rebuild()
  }

  private func rebuild() {
    let context = screen.context
    let reading = context.clock.state
    let clock = reading.clock
    let timer = context.settings.state.timerSeconds
    let shown = clock.isStarted ? reading.seconds : idleSecondsOf(clock.kind, timer)
    let canChoose = !clock.isStarted && clock.kind == .timer
    ruler.seconds = shown
    ruler.onChoose = canChoose ? { [weak context] minutes in context?.settings.chooseTimer(minutes) } : nil
    let canChooseOutputs = context.canChooseOutput
    let width = bounds.width - Spacing.medium * 2
    guard width > 0 else { return }
    let labels = labelsFor(width, isStarted: clock.isStarted, hasMore: canChooseOutputs)
    let key = [
      "\(clock)", "\(shown)", "\(reading.isFinished)", "\(canChooseOutputs)", "\(labels)", "\(isCompact)",
      "\(context.settings.state.isAlarmOn)", "\(context.canProjectClock)",
    ].joined(separator: "|")
    guard key != lastKey else { return }
    lastKey = key
    card.removeAllSubviews()
    ruler.removeFromSuperview()
    let rulerRow = row([ruler, alarmButton(isEnabled: clock.kind == .timer)], spacing: Spacing.small)
    let time =
      canChoose
      ? timeButton(shown)
      : timeLabel(clock.kind, shown, isEnding: clock.isStarted && ServiceClock.isEnding(clock.kind, shown))
    var controls: [NSView] = [kindSelector(clock, labels)]
    if isCompact {
      controls += [rulerRow, time]
    } else {
      controls += [spacer(), time]
    }
    controls += buttons(clock, isFinished: reading.isFinished, canChooseOutputs: canChooseOutputs)
    let line = row(controls, spacing: Spacing.small)
    let body: NSView = isCompact ? line : stretchedColumn([rulerRow, line], spacing: Spacing.small)
    _ = card.pin(body, Insets.symmetric(horizontal: Spacing.medium, vertical: isCompact ? Spacing.small : Spacing.medium))
  }

  private func labelsFor(_ width: CGFloat, isStarted: Bool, hasMore: Bool) -> ClockLabels {
    if isCompact { return .none }
    let needed = (isStarted ? ClockCardView.minWidthRunning : ClockCardView.minWidthIdle) + (hasMore ? ClockCardView.extraWidth : 0)
    if width >= needed { return .all }
    return isStarted ? .none : .selected
  }

  private func timeLabel(_ kind: ClockKind, _ seconds: Int, isEnding: Bool = false) -> AppLabel {
    let text = ServiceClock.textOf(seconds)
    let label = AppLabel(
      text, font: AppFont.digits(ClockCardView.timeSize, weight: .light), color: { isEnding ? $0.danger : $0.accent })
    label.setAccessibilityLabel("\(ServiceClock.contentOf(kind, seconds).title), \(text)")
    label.setContentCompressionResistancePriority(.defaultHigh, for: .horizontal)
    return label
  }

  private func timeButton(_ seconds: Int) -> NSView {
    let button = AppButton("", kind: .outlined) { [weak self] in self?.chooseExact(seconds) }
    button.look = { palette in
      var look = ButtonLook.of(.outlined, palette)
      look.padding = 10
      return look
    }
    button.isTall = true
    button.toolTip = "Elegir el tiempo exacto"
    let content = row([IconView(.pencil, size: 16, color: { $0.accent }), timeLabel(.timer, seconds)], spacing: 6)
    button.addSubview(content)
    NSLayoutConstraint.activate([
      content.centerXAnchor.constraint(equalTo: button.centerXAnchor), content.centerYAnchor.constraint(equalTo: button.centerYAnchor),
      button.widthAnchor.constraint(equalTo: content.widthAnchor, constant: 20),
    ])
    button.setAccessibilityLabel("Elegir el tiempo exacto, \(ServiceClock.textOf(seconds))")
    return button
  }

  private func chooseExact(_ seconds: Int) {
    askExactTime(in: screen.dialogs.window, seconds: seconds).onValue { [weak self] chosen in
      if let chosen = chosen { self?.screen.context.settings.chooseExactTimer(chosen) }
    }
  }

  private func alarmButton(isEnabled: Bool) -> NSView {
    let context = screen.context
    let isOn = context.settings.state.isAlarmOn
    let button = AppButton("", kind: .icon, icon: isOn ? .bell : .bellOff) { [weak context] in context?.clock.toggleAlarm() }
    button.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.foreground = isOn ? palette.accent : palette.mutedText
      look.iconSize = 20
      return look
    }
    let label = isOn ? "Silenciar el aviso" : "Aviso en silencio. Encenderlo"
    button.toolTip = label
    button.setAccessibilityLabel(label)
    button.isEnabled = isEnabled
    return button
  }

  private func kindSelector(_ clock: ServiceClock, _ labels: ClockLabels) -> NSView {
    let context = screen.context
    let box = BoxView { BoxLook(fill: $0.background, radius: Spacing.controlRadius + 3) }
    let options = [(ClockKind.timer, "Temporizador", AppIcon.hourglass), (.stopwatch, "Cronómetro", .stopwatch)].map {
      kind, label, icon -> NSView in
      let isSelected = kind == clock.kind
      let hasLabel = labels == .all || (labels == .selected && isSelected)
      let button = AppButton(hasLabel ? label : "", kind: .text, icon: icon) { [weak context] in context?.clock.choose(kind) }
      button.look = { palette in
        var look = ButtonLook.of(.text, palette)
        look.padding = 10
        look.gap = 6
        look.minWidth = Spacing.controlHeight
        look.background = isSelected ? palette.accentSurface : nil
        let color = isSelected ? palette.accent : palette.mutedText
        look.foreground = clock.isStarted && !isSelected ? color.withAlphaComponent(0.5) : color
        return look
      }
      button.isEnabled = !clock.isStarted
      button.isSelected = isSelected
      button.setAccessibilityLabel(label)
      button.setAccessibilityValue(isSelected ? "Elegido" : nil)
      if !hasLabel { button.toolTip = label }
      return button
    }
    _ = box.pin(row(options, spacing: 0), Insets.all(3))
    return box
  }

  private func buttons(_ clock: ServiceClock, isFinished: Bool, canChooseOutputs: Bool) -> [NSView] {
    let context = screen.context
    var parts: [NSView] = []
    if !clock.isStarted {
      parts.append(mainButton("Iniciar") { [weak context] in context?.projectClock() })
    } else if !isFinished {
      parts.append(mainButton(clock.isRunning ? "Pausar" : "Seguir") { [weak context] in context?.clock.toggle() })
    }
    if clock.isStarted && context.canProjectClock {
      parts.append(iconButton(.play, "Proyectar el tiempo") { [weak context] in context?.projectClock() })
    }
    if canChooseOutputs {
      parts.append(iconButton(.screenPlay, "Proyectar el tiempo en…") { [weak context] in context?.projectClockIn() })
    }
    if clock.isStarted {
      parts.append(iconButton(.close, "Terminar el tiempo") { [weak context] in context?.clock.stop() })
    }
    return parts
  }

  private func mainButton(_ label: String, _ action: @escaping () -> Void) -> NSView {
    let button = AppButton(label, kind: .outlined, onPress: action)
    button.look = { palette in
      var look = ButtonLook.of(.outlined, palette)
      look.padding = 14
      look.foreground = palette.accent
      look.border = palette.accent
      return look
    }
    button.isTall = true
    return button
  }

  private func iconButton(_ icon: AppIcon, _ label: String, _ action: @escaping () -> Void) -> NSView {
    let button = AppButton("", kind: .icon, icon: icon, onPress: action)
    button.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.iconSize = 20
      return look
    }
    button.toolTip = label
    button.setAccessibilityLabel(label)
    return button
  }
}

public func askExactTime(in window: NSWindow?, seconds: Int) -> Deferred<Int?> {
  Deferred { finish in
    var sheet: QuestionSheet?
    var answered = false
    var hours = seconds / 3600
    var minutes = seconds / 60 % 60
    var rest = seconds % 60
    let total = { hours * 3600 + minutes * 60 + rest }
    let answer = { (value: Int?) in
      guard !answered else { return }
      answered = true
      sheet?.close { finish(.success(value)) }
      sheet = nil
    }
    let done = AppButton("Listo", kind: .filled) {
      answer(min(max(total(), ServiceClock.minSeconds), ServiceClock.maxSeconds))
    }
    let refresh = { done.isEnabled = total() > 0 }
    let wheels = [
      NumberWheel(value: hours, count: 24, unit: "h", label: "Horas") { hours = $0; refresh() },
      NumberWheel(value: minutes, count: 60, unit: "min", label: "Minutos") { minutes = $0; refresh() },
      NumberWheel(value: rest, count: 60, unit: "seg", label: "Segundos") { rest = $0; refresh() },
    ]
    let band = BoxView { BoxLook(fill: $0.raised, radius: Spacing.controlRadius) }
    band.translatesAutoresizingMaskIntoConstraints = false
    let line = NSStackView(views: wheels)
    line.distribution = .fillEqually
    line.translatesAutoresizingMaskIntoConstraints = false
    let holder = FlippedView()
    holder.translatesAutoresizingMaskIntoConstraints = false
    holder.addSubview(band)
    _ = holder.pin(line)
    NSLayoutConstraint.activate([
      band.leadingAnchor.constraint(equalTo: holder.leadingAnchor), band.trailingAnchor.constraint(equalTo: holder.trailingAnchor),
      band.centerYAnchor.constraint(equalTo: holder.centerYAnchor), band.heightAnchor.constraint(equalToConstant: NumberWheel.rowHeight),
    ])
    refresh()
    let cancel = AppButton("Cancelar", kind: .outlined) { answer(nil) }
    let created = QuestionSheet(
      icon: .hourglass, title: "Tiempo exacto", detail: "Gira cada rueda o escribe el número.", content: holder,
      actions: [cancel, done])
    created.onCancel = { answer(nil) }
    created.onReturn = { if total() > 0 { done.performClick(nil) } }
    sheet = created
    created.present(over: window, palette: (window as? PaletteHost)?.palette ?? .dark)
    _ = created.makeFirstResponder(wheels[1])
  }
}
