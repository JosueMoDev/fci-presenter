import AppKit
import Core

public let sampleVerse = ProjectionState(
  liveFragment: Fragment(
    id: "sample",
    text:
      "Porque de tal manera amó Dios al mundo, que ha dado á su Hijo unigénito, para que todo aquel que en él cree, no se pierda, mas tenga vida eterna.",
    citation: "Juan 3:16 · RVR1909"))

public func deviceIconOf(_ output: Output) -> AppIcon {
  if output.device == .tablet { return .tablet }
  if output.connection == .airPlay { return .television }
  return .screen
}

public final class DeviceIconView: BoxView {
  private let iconView: IconView

  public init(output: Output, isProjecting: Bool) {
    iconView = IconView(deviceIconOf(output), size: 22, color: { isProjecting ? $0.accent : $0.mutedText })
    super.init { BoxLook(fill: isProjecting ? $0.accentSurface : $0.panel, radius: Spacing.controlRadius) }
    translatesAutoresizingMaskIntoConstraints = false
    setAccessibilityIdentifier("output-device-\(DeviceIconView.deviceName(output))")
    addSubview(iconView)
    iconView.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      widthAnchor.constraint(equalToConstant: 40), heightAnchor.constraint(equalToConstant: 40),
      iconView.centerXAnchor.constraint(equalTo: centerXAnchor), iconView.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
  }

  public required init?(coder: NSCoder) { nil }

  private static func deviceName(_ output: Output) -> String {
    switch deviceIconOf(output) {
    case .tablet: return "tablet"
    case .television: return "television"
    default: return "monitor"
    }
  }
}

public final class StatusDot: NSView, PaletteObserver {
  private let isOn: Bool

  public init(isOn: Bool) {
    self.isOn = isOn
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    widthAnchor.constraint(equalToConstant: 8).isActive = true
    heightAnchor.constraint(equalToConstant: 8).isActive = true
  }

  public required init?(coder: NSCoder) { nil }

  public func paletteDidChange() { needsDisplay = true }

  public override func draw(_ dirtyRect: NSRect) {
    (isOn ? palette.positive : palette.mutedText).setFill()
    NSBezierPath(ovalIn: bounds).fill()
  }
}

public func outputStatusView(isProjecting: Bool) -> NSView {
  let color: (Palette) -> NSColor = { isProjecting ? $0.positive : $0.mutedText }
  return row(
    [StatusDot(isOn: isProjecting), AppLabel(isProjecting ? "Proyectando" : "Sin proyectar", font: AppFont.medium(13), color: color)],
    spacing: Spacing.small)
}

public func connectionView(_ connection: OutputConnection) -> NSView {
  let (icon, name): (AppIcon, String)
  switch connection {
  case .cable: (icon, name) = (.cable, "Cable")
  case .airPlay: (icon, name) = (.airPlay, "AirPlay")
  case .sidecar: (icon, name) = (.sidecar, "Sidecar")
  }
  return row([IconView(icon, size: 18), AppLabel(name, font: AppFont.medium(13))], spacing: Spacing.small)
}

public final class NoOutputsView: BoxView {
  public init() {
    super.init { palette in
      var look = BoxLook(border: palette.fieldBorder, radius: 16)
      look.isDashed = true
      return look
    }
    translatesAutoresizingMaskIntoConstraints = false
    let title = AppLabel("No hay pantallas conectadas", font: AppFont.semibold(16))
    title.alignment = .center
    let hint = AppLabel(
      "Conecta la TV por cable o por AirPlay y aparecerá aquí sola.", font: AppFont.regular(14), color: { $0.mutedText },
      lines: 0)
    hint.alignment = .center
    hint.preferredMaxLayoutWidth = 300
    hint.widthAnchor.constraint(lessThanOrEqualToConstant: 300).isActive = true
    let content = column([IconView(.screen, size: 44, color: { $0.mutedText }), title, hint], spacing: Spacing.small, alignment: .centerX)
    _ = pin(content, Insets.all(Spacing.large))
  }

  public required init?(coder: NSCoder) { nil }
}

public final class OutputStageView: LiveView {
  public static let leastHeight: CGFloat = 72
  public static let fittedRowPriority = NSLayoutConstraint.Priority(740)
  private static let wholePriority = NSLayoutConstraint.Priority(700)
  private static let fitPriority = NSLayoutConstraint.Priority(650)
  private let output: Output
  private let live: LiveOutputView
  private let dim = BoxView { _ in BoxLook(fill: NSColor(hex: 0x9900_0000)) }

  public init(context: AppContext, output: Output, isProjecting: Bool) {
    self.output = output
    live = LiveOutputView(context: context, outputId: output.id, isPreview: true)
    super.init(frame: .zero)
    wantsLayer = true
    layer?.backgroundColor = OutputStyle.black.cgColor
    addSubview(live)
    addSubview(dim)
    dim.translatesAutoresizingMaskIntoConstraints = false
    dim.isHidden = isProjecting
    setAccessibilityIdentifier("output-stage-\(output.id)")
    live.setAccessibilityIdentifier("output-drawing-\(output.id)")
    dim.setAccessibilityIdentifier("output-dim-\(output.id)")
    let ratio = CGFloat(output.width) / CGFloat(max(1, output.height))
    let fits = live.widthAnchor.constraint(equalTo: widthAnchor)
    fits.priority = OutputStageView.fitPriority
    let fitsHeight = live.heightAnchor.constraint(equalTo: heightAnchor)
    fitsHeight.priority = OutputStageView.fitPriority
    let wholeHeight = heightAnchor.constraint(equalTo: widthAnchor, multiplier: 9.0 / 16.0)
    wholeHeight.priority = OutputStageView.wholePriority
    NSLayoutConstraint.activate([
      wholeHeight, heightAnchor.constraint(lessThanOrEqualTo: widthAnchor, multiplier: 9.0 / 16.0),
      heightAnchor.constraint(greaterThanOrEqualToConstant: OutputStageView.leastHeight),
      live.centerXAnchor.constraint(equalTo: centerXAnchor), live.centerYAnchor.constraint(equalTo: centerYAnchor),
      live.widthAnchor.constraint(equalTo: live.heightAnchor, multiplier: ratio),
      live.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor),
      live.heightAnchor.constraint(lessThanOrEqualTo: heightAnchor), fits, fitsHeight,
      dim.leadingAnchor.constraint(equalTo: live.leadingAnchor), dim.trailingAnchor.constraint(equalTo: live.trailingAnchor),
      dim.topAnchor.constraint(equalTo: live.topAnchor), dim.bottomAnchor.constraint(equalTo: live.bottomAnchor),
    ])
    setAccessibilityElement(false)
  }

  public required init?(coder: NSCoder) { nil }
}

public final class OutputSampleView: LiveView {
  public let live: LiveOutputView

  public init(context: AppContext, output: Output, textSize: OutputTextSize? = nil, imageShade: ImageShade? = nil) {
    live = LiveOutputView(context: context, outputId: output.id, isPreview: true)
    super.init(frame: .zero)
    let state = context.projection.state
    live.fixedState = state.liveFragment == nil ? sampleVerse : state.with(mode: .normal)
    live.textSize = textSize
    live.imageShade = imageShade
    live.showsAnimation = false
    live.wantsLayer = true
    live.layer?.cornerRadius = Spacing.small
    live.layer?.masksToBounds = true
    addSubview(live)
    let ratio = CGFloat(output.width) / CGFloat(max(1, output.height))
    let wide = live.widthAnchor.constraint(equalTo: widthAnchor)
    wide.priority = .defaultHigh
    NSLayoutConstraint.activate([
      live.topAnchor.constraint(equalTo: topAnchor), live.bottomAnchor.constraint(equalTo: bottomAnchor),
      live.centerXAnchor.constraint(equalTo: centerXAnchor),
      live.widthAnchor.constraint(equalTo: live.heightAnchor, multiplier: ratio),
      live.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor), live.heightAnchor.constraint(lessThanOrEqualToConstant: 320),
      wide,
    ])
  }

  public required init?(coder: NSCoder) { nil }
}

public func askOutputSlider(
  in window: NSWindow?, context: AppContext, icon: AppIcon, title: String, output: Output, percents: [Int], current: Int,
  initial: Int, sampleOf: @escaping (Int) -> OutputSampleView, lowEnd: NSView, highEnd: NSView, noteOf: ((Int) -> String?)? = nil
) -> Deferred<Int?> {
  Deferred { finish in
    var sheet: QuestionSheet?
    var chosen = current
    var answered = false
    let answer = { (value: Int?) in
      guard !answered else { return }
      answered = true
      sheet?.close { finish(.success(value)) }
      sheet = nil
    }
    let sampleHolder = FlippedView()
    sampleHolder.translatesAutoresizingMaskIntoConstraints = false
    let note = AppLabel("", font: AppFont.regular(13), color: { $0.mutedText })
    note.alignment = .center
    note.heightAnchor.constraint(equalToConstant: 20).isActive = true
    note.isHidden = noteOf == nil
    let showSample = { (index: Int) in
      sampleHolder.removeAllSubviews()
      _ = sampleHolder.pin(sampleOf(index))
      note.setText(noteOf?(index) ?? "")
    }
    let slider = SteppedSlider(
      count: percents.count, index: current, initialIndex: initial, labelOf: { "\(percents[$0]) %" },
      onChanged: { index in
        chosen = index
        showSample(index)
      })
    slider.translatesAutoresizingMaskIntoConstraints = false
    let ends = [lowEnd, highEnd]
    ends.forEach { $0.setAccessibilityElement(false) }
    let sliderRow = row([lowEnd, slider, highEnd], spacing: 18, alignment: .top)
    let content = stretchedColumn([sampleHolder, sliderRow, note], spacing: Spacing.medium)
    showSample(current)
    let reset = AppButton("Restablecer", kind: .text) {
      slider.setIndex(initial)
      chosen = initial
      showSample(initial)
    }
    let cancel = AppButton("Cancelar", kind: .outlined) { answer(nil) }
    let save = AppButton("Guardar", kind: .filled) { answer(chosen) }
    let created = QuestionSheet(
      icon: icon, title: title, detail: output.name, content: content, actions: [cancel, save], sideAction: reset, width: 560)
    created.onCancel = { answer(nil) }
    sheet = created
    created.present(over: window, palette: (window as? PaletteHost)?.palette ?? .dark)
    _ = created.makeFirstResponder(slider)
  }
}

private func letters(_ size: CGFloat, _ color: @escaping (Palette) -> NSColor) -> NSView {
  AppLabel("Aa", font: AppFont.semibold(size), color: color)
}

extension Screen {
  public func chooseTextSize(_ output: Output) {
    let current = context.settings.state.textSizeOf(output.id)
    let all = OutputTextSize.allCases
    askOutputSlider(
      in: dialogs.window, context: context, icon: .textSize, title: "Tamaño del texto", output: output,
      percents: all.map { $0.percent }, current: all.firstIndex(of: current) ?? 0,
      initial: all.firstIndex(of: .normal) ?? 0,
      sampleOf: { [context] in OutputSampleView(context: context, output: output, textSize: all[$0]) },
      lowEnd: letters(15) { $0.mutedText }, highEnd: letters(32) { $0.text }
    ).onValue { [weak self] index in
      guard let index = index, let self = self else { return }
      self.context.settings.resizeText(output.id, all[index]).onValue { [weak self] isSaved in
        if !isSaved { self?.context.notify("No se pudo guardar el tamaño. Vale hasta cerrar la app.") }
      }
    }
  }

  public func chooseImageShade(_ output: Output) {
    let current = context.settings.state.imageShadeOf(output.id)
    let all = ImageShade.allCases
    let full = all.firstIndex(of: .full) ?? 0
    askOutputSlider(
      in: dialogs.window, context: context, icon: .translucent, title: "Degradado de la imagen", output: output,
      percents: all.map { $0.percent }, current: all.firstIndex(of: current) ?? 0, initial: full,
      sampleOf: { [context] in OutputSampleView(context: context, output: output, imageShade: all[$0]) },
      lowEnd: IconView(.transparent, size: 24, color: { $0.mutedText }), highEnd: IconView(.opaque, size: 24, color: { $0.text }),
      noteOf: { $0 == full ? nil : "Con una imagen clara, el texto puede leerse peor" }
    ).onValue { [weak self] index in
      guard let index = index, let self = self else { return }
      self.context.settings.shadeImage(output.id, all[index]).onValue { [weak self] isSaved in
        if !isSaved { self?.context.notify("No se pudo guardar el degradado. Vale hasta cerrar la app.") }
      }
    }
  }
}
