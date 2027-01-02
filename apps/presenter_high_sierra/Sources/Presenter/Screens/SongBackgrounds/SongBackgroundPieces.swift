import AppKit
import Core

final class LayerHostView: NSView {
  private let hosted: [CALayer]

  init(_ layers: [CALayer]) {
    hosted = layers
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    wantsLayer = true
    layer?.masksToBounds = true
    layers.forEach { layer?.addSublayer($0) }
  }

  required init?(coder: NSCoder) { nil }

  override func layout() {
    super.layout()
    withoutAnimation { hosted.forEach { $0.frame = bounds } }
  }

  override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    let scale = window?.backingScaleFactor ?? 1
    hosted.forEach { $0.contentsScale = scale }
    if window == nil {
      for layer in hosted {
        (layer as? OutputMotionLayer)?.stop()
        (layer as? OutputAnimationLayer)?.stop()
      }
    }
  }
}

func generalBackground(_ context: AppContext) -> NSView {
  let background = OutputBackgroundLayer()
  background.show(style: context.background.state, image: context.backgroundImage.state?.image, fades: false)
  return LayerHostView([background])
}

final class MotionBackdropView: NSView {
  private static let sampleWidth: CGFloat = 440
  private let context: AppContext
  private let ownImage = CALayer()
  private let general = OutputBackgroundLayer()
  private let motion = OutputMotionLayer()
  private let host: LayerHostView
  private var imageName: String?
  private var loadedName: String?

  init(context: AppContext) {
    self.context = context
    ownImage.contentsGravity = .resizeAspectFill
    ownImage.masksToBounds = true
    host = LayerHostView([general, ownImage, motion])
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    _ = pin(host)
  }

  required init?(coder: NSCoder) { nil }

  func show(motion next: BackgroundMotion, tempo: Tempo, imageName name: String?, isAnimated: Bool) {
    let style = context.background.state
    let own = name.flatMap { wanted in context.gallery.store.value?.first { $0.name == wanted } }
    let generalImage = context.backgroundImage.state?.image
    if own?.name != loadedName {
      loadedName = own?.name
      ownImage.contents = nil
      if let own = own {
        storedThumbnail(own, width: MotionBackdropView.sampleWidth).onValue { [weak self] image in
          guard let self = self, self.loadedName == own.name else { return }
          self.ownImage.contents = image
          if image == nil { self.general.show(style: style, image: nil, fades: false) }
        }
      }
    }
    ownImage.isHidden = own == nil
    general.isHidden = own == nil && generalImage == nil
    general.show(style: style, image: own == nil ? generalImage : nil, fades: false)
    motion.show(motion: next, tempo: tempo, style: style, isOverImage: own != nil || generalImage != nil, isAnimated: isAnimated)
  }
}

final class SongBackgroundSwitch: LiveView {
  private static let inset: CGFloat = 3

  init(selected: SongBackgroundKind, onSelect: @escaping (SongBackgroundKind) -> Void) {
    super.init(frame: .zero)
    let options: [NSView] = SongBackgroundKind.allCases.map { kind in
      let isSelected = kind == selected
      let button = AppButton(kind.label, kind: .text) { onSelect(kind) }
      button.setAccessibilityIdentifier("song-background-\(kind)")
      button.setAccessibilityRole(.radioButton)
      button.setAccessibilityValue(isSelected ? "1" : "0")
      button.look = { palette in
        var look = ButtonLook.of(.text, palette)
        look.minWidth = Spacing.controlHeight
        look.background = isSelected ? palette.accentSurface : nil
        look.foreground = isSelected ? palette.accent : palette.mutedText
        return look
      }
      return button
    }
    let line = NSStackView(views: options)
    line.distribution = .fillEqually
    line.spacing = 0
    line.translatesAutoresizingMaskIntoConstraints = false
    let box = BoxView { BoxLook(fill: $0.background, radius: Spacing.controlRadius + SongBackgroundSwitch.inset) }
    _ = box.pin(line, Insets.all(SongBackgroundSwitch.inset))
    _ = pin(box)
  }

  required init?(coder: NSCoder) { nil }
}

final class MotionChoiceView: LiveView {
  private static let columns = 2
  private let context: AppContext
  private var taps = TapTempo()
  private var cards: [(BackgroundMotion, SampleCard, MotionBackdropView)] = []
  private let rhythm = AppLabel("", font: AppFont.body)
  private var motion: BackgroundMotion?
  private var tempo: Tempo
  private var imageName: String?
  var onMotion: ((BackgroundMotion) -> Void)?
  var onTempo: ((Tempo) -> Void)?

  init(context: AppContext, motion: BackgroundMotion?, tempo: Tempo, imageName: String?) {
    self.context = context
    self.motion = motion
    self.tempo = tempo
    self.imageName = imageName
    super.init(frame: .zero)
    cards = BackgroundMotion.allCases.map { each in
      let backdrop = MotionBackdropView(context: context)
      let card = SampleCard(label: each.label, isSelected: each == motion, sample: backdrop) { [weak self] in self?.onMotion?(each) }
      card.setAccessibilityIdentifier("motion-\(each)")
      return (each, card, backdrop)
    }
    var rows: [NSView] = []
    var start = 0
    while start < cards.count {
      let line = NSStackView(views: cards[start..<min(start + MotionChoiceView.columns, cards.count)].map { $0.1 })
      line.distribution = .fillEqually
      line.alignment = .height
      line.spacing = Spacing.medium
      line.translatesAutoresizingMaskIntoConstraints = false
      rows.append(line)
      start += MotionChoiceView.columns
    }
    let grid = NSStackView(views: rows)
    grid.orientation = .vertical
    grid.distribution = .fillEqually
    grid.alignment = .width
    grid.spacing = Spacing.medium
    grid.translatesAutoresizingMaskIntoConstraints = false
    let tap = AppButton("Ritmo", kind: .outlined) { [weak self] in self?.tap() }
    tap.toolTip = "Pulsa cuatro veces o más al compás de la música"
    tap.setAccessibilityIdentifier("rhythm-tap")
    let calm = AppButton("Tranquilo", kind: .outlined) { [weak self] in self?.calm() }
    calm.setAccessibilityIdentifier("rhythm-calm")
    _ = pin(stretchedColumn([grid, WrapView(spacing: Spacing.small, items: [tap, calm, rhythm])], spacing: Spacing.medium))
    refresh()
  }

  required init?(coder: NSCoder) { nil }

  func show(motion next: BackgroundMotion?, tempo nextTempo: Tempo, imageName name: String?) {
    motion = next
    tempo = nextTempo
    imageName = name
    refresh()
  }

  private var now: Date { context.ports.now() }

  private func refresh() {
    for (each, card, backdrop) in cards {
      card.isSelected = each == motion
      backdrop.show(motion: each, tempo: tempo, imageName: imageName, isAnimated: each == motion)
    }
    let text: String
    if taps.count > 0 && taps.count < TapTempo.minTaps {
      text = "\(taps.count) de \(TapTempo.minTaps)"
    } else {
      text = tempo.isCalm ? "Ritmo tranquilo" : "\(Int(tempo.beatsPerMinute.rounded())) pulsos por minuto"
    }
    if text != rhythm.stringValue {
      rhythm.setText(text)
      NSAccessibility.post(element: rhythm, notification: .announcementRequested, userInfo: [.announcement: text])
    }
  }

  private func tap() {
    let moment = now
    let next = taps.tap(moment)
    guard next != taps else { return }
    taps = next
    if let beats = next.beatsPerMinute { onTempo?(tempo.following(beats, moment)) } else { refresh() }
  }

  private func calm() {
    taps = TapTempo()
    onTempo?(tempo.calmed(now))
  }
}

func behindChoice(imageCount: Int, onGeneral: @escaping () -> Void, onImages: @escaping () -> Void) -> NSView {
  let general = ChoiceButton("Fondo general", isSelected: imageCount == 0, onPress: onGeneral)
  general.setAccessibilityIdentifier("behind-general")
  let label = imageCount == 0 ? "Elegir imágenes" : imageCount == 1 ? "1 imagen" : "\(imageCount) imágenes"
  let images = ChoiceButton(label, isSelected: imageCount > 0, onPress: onImages)
  images.setAccessibilityIdentifier("behind-images")
  return WrapView(spacing: Spacing.small, items: [AppLabel("Detrás", font: AppFont.body), general, images])
}

func generalBackgroundSample(_ context: AppContext) -> NSView {
  let sample = generalBackground(context)
  sample.layer?.cornerRadius = Spacing.controlRadius
  let ratio = sample.widthAnchor.constraint(equalTo: sample.heightAnchor, multiplier: 16.0 / 9.0)
  ratio.isActive = true
  sample.widthAnchor.constraint(lessThanOrEqualToConstant: 420).isActive = true
  let wide = sample.widthAnchor.constraint(equalToConstant: 420)
  wide.priority = .defaultHigh
  wide.isActive = true
  let text = AppLabel("La canción usa el fondo general, el que esté elegido.", font: AppFont.body, lines: 0)
  text.alignment = .center
  let holder = FlippedView()
  holder.translatesAutoresizingMaskIntoConstraints = false
  let content = column([sample, text], spacing: Spacing.medium, alignment: .centerX)
  holder.addSubview(content)
  NSLayoutConstraint.activate([
    content.centerXAnchor.constraint(equalTo: holder.centerXAnchor), content.centerYAnchor.constraint(equalTo: holder.centerYAnchor),
    content.widthAnchor.constraint(lessThanOrEqualTo: holder.widthAnchor), content.heightAnchor.constraint(lessThanOrEqualTo: holder.heightAnchor),
  ])
  return holder
}
