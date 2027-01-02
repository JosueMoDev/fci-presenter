import AppKit
import Core

public final class OutputCardView: LiveView {
  public static let minWideWidth: CGFloat = 480
  private static let padding: CGFloat = 12

  private let screen: Screen
  private let output: Output
  private let isProjecting: Bool
  private let isWide: Bool
  private let stage: OutputStageView

  public init(screen: Screen, output: Output, isProjecting: Bool, isWide: Bool) {
    self.screen = screen
    self.output = output
    self.isProjecting = isProjecting
    self.isWide = isWide
    stage = OutputStageView(context: screen.context, output: output, isProjecting: isProjecting)
    super.init(frame: .zero)
    setAccessibilityIdentifier("output-card-\(output.id)")
    build()
  }

  public required init?(coder: NSCoder) { nil }

  private func build() {
    let context = screen.context
    let apart = context.apart.state[output.id]?.projection
    let hasImage = context.songRotations.hasBackgroundImage
    let card = BoxView { [isProjecting] palette in
      var look = BoxLook(fill: palette.raised, border: isProjecting ? palette.accent : palette.border, radius: 16)
      look.borderWidth = isProjecting ? 2 : 1
      return look
    }
    card.setAccessibilityIdentifier("output-frame-\(output.id)")
    card.wantsLayer = true
    card.layer?.cornerRadius = 16
    card.layer?.masksToBounds = true
    let facts = factsView(apart)
    let buttons = buttonsView(apart, hasImage: hasImage)
    let padding = OutputCardView.padding
    if isWide {
      stage.wantsLayer = true
      stage.layer?.cornerRadius = Spacing.small
      stage.layer?.masksToBounds = true
      let stageBox = FlippedView()
      stageBox.translatesAutoresizingMaskIntoConstraints = false
      stageBox.addSubview(stage)
      NSLayoutConstraint.activate([
        stage.leadingAnchor.constraint(equalTo: stageBox.leadingAnchor),
        stage.trailingAnchor.constraint(equalTo: stageBox.trailingAnchor),
        stage.centerYAnchor.constraint(equalTo: stageBox.centerYAnchor),
        stage.topAnchor.constraint(greaterThanOrEqualTo: stageBox.topAnchor),
      ])
      let side = FlippedView()
      side.translatesAutoresizingMaskIntoConstraints = false
      side.addSubview(facts)
      side.addSubview(buttons)
      NSLayoutConstraint.activate([
        facts.topAnchor.constraint(equalTo: side.topAnchor), facts.leadingAnchor.constraint(equalTo: side.leadingAnchor),
        facts.trailingAnchor.constraint(equalTo: side.trailingAnchor),
        buttons.topAnchor.constraint(greaterThanOrEqualTo: facts.bottomAnchor, constant: Spacing.small),
        buttons.leadingAnchor.constraint(equalTo: side.leadingAnchor),
        buttons.trailingAnchor.constraint(equalTo: side.trailingAnchor), buttons.bottomAnchor.constraint(equalTo: side.bottomAnchor),
      ])
      card.addSubview(stageBox)
      card.addSubview(side)
      NSLayoutConstraint.activate([
        stageBox.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: padding),
        stageBox.topAnchor.constraint(equalTo: card.topAnchor, constant: padding),
        stageBox.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -padding),
        side.leadingAnchor.constraint(equalTo: stageBox.trailingAnchor, constant: padding),
        side.widthAnchor.constraint(equalTo: stageBox.widthAnchor, constant: -padding),
        side.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -padding),
        side.topAnchor.constraint(equalTo: card.topAnchor, constant: padding),
        side.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -padding),
      ])
    } else {
      card.addSubview(stage)
      card.addSubview(facts)
      card.addSubview(buttons)
      NSLayoutConstraint.activate([
        stage.topAnchor.constraint(equalTo: card.topAnchor), stage.leadingAnchor.constraint(equalTo: card.leadingAnchor),
        stage.trailingAnchor.constraint(equalTo: card.trailingAnchor),
        facts.topAnchor.constraint(equalTo: stage.bottomAnchor, constant: padding),
        facts.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: padding),
        facts.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -padding),
        buttons.topAnchor.constraint(equalTo: facts.bottomAnchor),
        buttons.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: padding),
        buttons.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -padding),
        buttons.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -padding),
      ])
    }
    _ = pin(card)
  }

  private func factsView(_ apart: ProjectionState?) -> NSView {
    let name = AppLabel(output.name, font: AppFont.semibold(15), lines: 0)
    name.toolTip = ([output.name] + (output.brand.map { [$0] } ?? [])).joined(separator: " · ")
    let heading = row(
      [DeviceIconView(output: output, isProjecting: isProjecting), column([name, statusView()], spacing: 2)],
      spacing: 12, alignment: .top)
    var parts: [NSView] = [
      heading, gap(Spacing.small), BoxView { BoxLook(fill: $0.border) }.fixed(height: 1), gap(Spacing.small),
      fact("Resolución", AppLabel("\(output.width) × \(output.height) px", font: AppFont.medium(13))),
    ]
    if let connection = output.connection {
      parts.append(gap(Spacing.small / 2))
      parts.append(fact("Conexión", connectionView(connection)))
    }
    parts.append(gap(Spacing.small))
    if let apart = apart, let notice = apartNotice(apart) {
      parts.append(notice)
      parts.append(gap(Spacing.small))
    }
    return stretchedColumn(parts)
  }

  private func statusView() -> NSView {
    let status = outputStatusView(isProjecting: isProjecting)
    status.setAccessibilityIdentifier("output-status-\(output.id)")
    return status
  }

  private func fact(_ label: String, _ value: NSView) -> NSView {
    let name = AppLabel(label, font: AppFont.regular(13), color: { $0.mutedText })
    return row([name, spacer(), value], spacing: Spacing.small).fixed(height: 20)
  }

  private func buttonsView(_ apart: ProjectionState?, hasImage: Bool) -> NSView {
    let isCompact = apart != nil
    var tools: [NSView] = [textSizeButton(isCompact: isCompact)]
    if hasImage { tools.append(imageShadeButton()) }
    if apart != nil { tools.append(releaseButton()) }
    let toolRow = NSStackView(views: tools)
    toolRow.distribution = .fillEqually
    toolRow.spacing = Spacing.small
    toolRow.translatesAutoresizingMaskIntoConstraints = false
    return FilledWrapView(spacing: Spacing.small, isFirstWider: true, items: [toggleButton(isCompact: isCompact), toolRow])
  }

  private func toggleButton(isCompact: Bool) -> NSView {
    let context = screen.context
    let output = self.output
    let outputs = context.outputs.state
    let isOpen = outputs.openIds.contains(output.id)
    let button: AppButton
    if isOpen {
      button = AppButton("Dejar de proyectar", kind: .outlined, icon: isCompact ? nil : .power)
      button.look = { palette in
        var look = ButtonLook.of(.outlined, palette)
        look.border = palette.accent
        look.font = AppFont.semibold(14)
        look.padding = isCompact ? 10 : 12
        return look
      }
    } else {
      let title = output.hasOperator ? "Ventana pequeña" : "Proyectar"
      button = AppButton(title, kind: .filled, icon: .play)
      button.look = { palette in
        var look = ButtonLook.of(.filled, palette)
        look.font = AppFont.semibold(14)
        look.padding = 12
        return look
      }
      if output.hasOperator {
        button.toolTip = "Proyectar en ventana pequeña"
        button.setAccessibilityLabel("Proyectar en ventana pequeña")
      }
    }
    button.isTall = true
    button.setAccessibilityIdentifier("output-toggle")
    button.isEnabled = !outputs.busyIds.contains(output.id)
    button.onPress = { [weak context] in context?.outputs.toggle(output) }
    return button
  }

  private func textSizeButton(isCompact: Bool) -> NSView {
    let size = screen.context.settings.state.textSizeOf(output.id)
    let output = self.output
    let button = AppButton("Aa", kind: .outlined) { [weak screen] in screen?.chooseTextSize(output) }
    button.look = { palette in
      var look = ButtonLook.of(.outlined, palette)
      look.padding = isCompact ? 8 : 12
      return look
    }
    button.isTall = true
    button.setAccessibilityLabel("Tamaño del texto en \(output.name), \(size.percent) %")
    return button
  }

  private func imageShadeButton() -> NSView {
    let shade = screen.context.settings.state.imageShadeOf(output.id)
    let output = self.output
    let button = AppButton("", kind: .outlined, icon: .translucent) { [weak screen] in screen?.chooseImageShade(output) }
    button.look = { palette in
      var look = ButtonLook.of(.outlined, palette)
      look.padding = 12
      return look
    }
    button.isTall = true
    button.toolTip = "Degradado de la imagen"
    button.setAccessibilityLabel("Degradado de la imagen, \(shade.percent) %")
    return button
  }

  private func releaseButton() -> NSView {
    let output = self.output
    let button = AppButton("", kind: .outlined, icon: .screenPlayOff) { [weak screen] in
      screen?.context.apart.release(output.id)
    }
    button.look = { palette in
      var look = ButtonLook.of(.outlined, palette)
      look.padding = 8
      return look
    }
    button.isTall = true
    button.toolTip = "Volver a lo general"
    button.setAccessibilityLabel("Volver a lo general")
    return button
  }

  private func apartNotice(_ projection: ProjectionState) -> NSView? {
    guard let content = projection.liveContent, let fragment = projection.liveFragment else { return nil }
    let context = screen.context
    let output = self.output
    let box = BoxView { BoxLook(fill: $0.accentSurface, radius: Spacing.controlRadius) }
    let title = AppLabel("Aparte: \(content.title)", font: AppFont.semibold(13), lines: 0)
    var parts: [NSView] = [title, spacer()]
    if let running = context.slideshow.state[output.id] {
      parts.append(
        slideshowButton(isRunning: running, origin: content.origin, detail: "en \(output.name)", iconSize: 18) { [weak context] in
          context?.slideshow.toggle(output.id)
        })
    }
    let fragments = content.fragments
    if fragments.count > 1 {
      parts.append(
        smallButton(.up, "Anterior en \(output.name)", isEnabled: fragment != fragments.first) { [weak context] in
          context?.apart.previous(output.id)
        })
      parts.append(
        smallButton(.down, "Siguiente en \(output.name)", isEnabled: fragment != fragments.last) { [weak context] in
          context?.apart.next(output.id)
        })
    }
    _ = box.pin(row(parts, spacing: 0), Insets(top: 4, left: 4 + Spacing.small, bottom: 4, right: 4))
    return box
  }

  private func smallButton(_ icon: AppIcon, _ tooltip: String, isEnabled: Bool, _ action: @escaping () -> Void) -> NSView {
    let button = AppButton("", kind: .icon, icon: icon, onPress: action)
    button.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.height = 30
      look.iconSize = 18
      return look
    }
    button.toolTip = tooltip
    button.setAccessibilityLabel(tooltip)
    button.isEnabled = isEnabled
    return button
  }
}

public func slideshowButton(
  isRunning: Bool, origin: ContentOrigin?, detail: String = "(Espacio)", iconSize: CGFloat? = nil,
  _ action: @escaping () -> Void
) -> AppButton {
  let subject = origin == Visitors.origin ? "los textos" : "las imágenes"
  let tooltip = isRunning ? "Pausar \(subject) \(detail)" : "Seguir con \(subject) \(detail)"
  let button = AppButton("", kind: .icon, icon: isRunning ? .pause : .play, onPress: action)
  if let size = iconSize {
    button.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.height = 30
      look.iconSize = size
      return look
    }
  }
  button.toolTip = tooltip
  button.setAccessibilityLabel(tooltip)
  return button
}

public final class OutputGridView: LiveView {
  private static let minCardWidth: CGFloat = 260
  private static let gapSize: CGFloat = 12
  private static let minPerRow = 2
  private static let maxPerRow = 4

  private let screen: Screen
  public var availableHeight: (clip: NSView, inset: CGFloat)?
  private var lastKey: String?
  private var lastWidth: CGFloat = 0

  public init(screen: Screen) {
    self.screen = screen
    super.init(frame: .zero)
    let refresh: () -> Void = { [weak self] in self?.rebuild(force: true) }
    onChange(screen.context.outputs.store, refresh)
    onChange(screen.context.apart.store, refresh)
    onChange(screen.context.settings.store, refresh)
    onChange(screen.context.slideshow.store, refresh)
    onChange(screen.context.songRotations.live, refresh)
    onChange(screen.context.backgroundImage.store, refresh)
  }

  public required init?(coder: NSCoder) { nil }

  public override func layout() {
    super.layout()
    if abs(bounds.width - lastWidth) > 0.5 { rebuild(force: false) }
  }

  private var structureKey: String {
    let context = screen.context
    let outputs = context.outputs.state
    let settings = context.settings.state
    let cards = outputs.connected.map { output -> String in
      let apart = context.apart.state[output.id]?.projection
      return [
        output.id, output.name, "\(output.width)x\(output.height)", "\(outputs.openIds.contains(output.id))",
        "\(outputs.busyIds.contains(output.id))", apart?.liveContent?.title ?? "-", apart?.liveFragment?.id ?? "-",
        "\(context.slideshow.state[output.id].map { "\($0)" } ?? "-")", "\(settings.textSizeOf(output.id).percent)",
        "\(settings.imageShadeOf(output.id).percent)",
      ].joined(separator: "|")
    }
    return cards.joined(separator: ";") + "#\(context.songRotations.hasBackgroundImage)"
  }

  private func rebuild(force: Bool) {
    let width = bounds.width
    guard width > 0 else { return }
    let outputs = screen.context.outputs.state
    let fitting = Int((width + OutputGridView.gapSize) / (OutputGridView.minCardWidth + OutputGridView.gapSize))
    let perRow = min(min(max(fitting, OutputGridView.minPerRow), OutputGridView.maxPerRow), max(1, outputs.connected.count))
    let isWide = width / CGFloat(perRow) >= OutputCardView.minWideWidth
    let key = "\(perRow)-\(isWide)-\(structureKey)"
    guard key != lastKey else { return }
    lastKey = key
    lastWidth = width
    removeAllSubviews()
    var rows: [NSView] = []
    var start = 0
    while start < outputs.connected.count {
      let shown = Array(outputs.connected[start..<min(start + perRow, outputs.connected.count)])
      var cards: [NSView] = shown.map { output in
        OutputCardView(screen: screen, output: output, isProjecting: outputs.openIds.contains(output.id), isWide: isWide)
      }
      while cards.count < perRow { cards.append(FlippedView()) }
      let line = NSStackView(views: cards)
      line.distribution = .fillEqually
      line.alignment = .top
      line.spacing = OutputGridView.gapSize
      line.translatesAutoresizingMaskIntoConstraints = false
      if let first = cards.first {
        NSLayoutConstraint.activate(cards.dropFirst().map { $0.widthAnchor.constraint(equalTo: first.widthAnchor) })
      }

      rows.append(line)
      start += perRow
    }
    _ = pin(stretchedColumn(rows, spacing: OutputGridView.gapSize))
    fit(rows)
  }

  private func fit(_ rows: [NSView]) {
    guard let available = availableHeight, isDescendant(of: available.clip) else { return }
    NSLayoutConstraint.activate(
      rows.map { line in
        let fitted = line.heightAnchor.constraint(lessThanOrEqualTo: available.clip.heightAnchor, constant: -available.inset)
        fitted.priority = OutputStageView.fittedRowPriority
        return fitted
      })
  }
}
