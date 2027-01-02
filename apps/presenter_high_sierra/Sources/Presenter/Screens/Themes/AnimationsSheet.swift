import AppKit
import Core

private final class AnimationSampleView: NSView {
  private let background = OutputBackgroundLayer()
  private let motion = OutputAnimationLayer()

  init(context: AppContext, animation: OccasionAnimation, isAnimated: Bool) {
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    wantsLayer = true
    layer?.masksToBounds = true
    layer?.addSublayer(background)
    layer?.addSublayer(motion)
    motion.zoom = 1.4
    background.show(style: context.background.state, image: context.backgroundImage.state?.image, fades: false)
    motion.show(animation, isAnimated: isAnimated && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion, startsFull: true)
    heightAnchor.constraint(equalTo: widthAnchor, multiplier: 0.5).isActive = true
  }

  required init?(coder: NSCoder) { nil }

  func show(isAnimated: Bool, animation: OccasionAnimation) {
    motion.show(animation, isAnimated: isAnimated && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion, startsFull: true)
  }

  override func layout() {
    super.layout()
    withoutAnimation {
      background.frame = bounds
      motion.frame = bounds
    }
  }

  override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    if window == nil { motion.stop() }
    let scale = window?.backingScaleFactor ?? 1
    background.contentsScale = scale
    motion.contentsScale = scale
  }
}

private final class AnimationOptionView: NSControl, PaletteObserver {
  let animation: OccasionAnimation
  private let onChoose: () -> Void
  private let sample: AnimationSampleView
  private let check = IconView(.check, size: 20, color: { $0.accent })
  var isChosen: Bool { didSet { if isChosen != oldValue { refresh() } } }

  init(context: AppContext, animation: OccasionAnimation, isChosen: Bool, onChoose: @escaping () -> Void) {
    self.animation = animation
    self.isChosen = isChosen
    self.onChoose = onChoose
    sample = AnimationSampleView(context: context, animation: animation, isAnimated: true)
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    wantsLayer = true
    layer?.cornerRadius = Spacing.controlRadius
    layer?.masksToBounds = true
    setAccessibilityElement(true)
    setAccessibilityRole(.radioButton)
    setAccessibilityIdentifier("animation-\(animation)")
    setAccessibilityLabel("\(animation.label), \(animation.occasion)")
    let label = AppLabel(animation.label, font: AppFont.body)
    label.lineBreakMode = .byTruncatingTail
    let occasion = AppLabel(animation.occasion, font: AppFont.regular(12), color: { $0.mutedText })
    occasion.lineBreakMode = .byTruncatingTail
    for text in [label, occasion] { text.setContentCompressionResistancePriority(.defaultLow, for: .horizontal) }
    let caption = FlippedView()
    caption.translatesAutoresizingMaskIntoConstraints = false
    _ = caption.pin(row([column([label, occasion], spacing: 0), spacer(), check], spacing: 0), Insets.symmetric(horizontal: 12, vertical: 8))
    let body = stretchedColumn([sample, caption])
    body.setAccessibilityElement(false)
    _ = pin(body)
    refresh()
  }

  required init?(coder: NSCoder) { nil }

  override var isFlipped: Bool { true }

  override var acceptsFirstResponder: Bool { true }

  override var canBecomeKeyView: Bool { true }

  func paletteDidChange() { refresh() }

  override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    refresh()
  }

  private func refresh() {
    check.isHidden = !isChosen
    setAccessibilityValue(isChosen ? "1" : "0")
    setAccessibilitySelected(isChosen)
    needsDisplay = true
  }

  override func draw(_ dirtyRect: NSRect) {
    (isChosen ? palette.accentSurface : palette.raised).setFill()
    bounds.fill()
  }

  override func viewWillDraw() {
    super.viewWillDraw()
    layer?.borderWidth = 2
    layer?.borderColor = (isChosen ? palette.accent : palette.border).cgColor
  }

  override func mouseDown(with event: NSEvent) {}

  override func mouseUp(with event: NSEvent) {
    if bounds.contains(convert(event.locationInWindow, from: nil)) { onChoose() }
  }

  override func keyDown(with event: NSEvent) {
    if [KeyCode.enter, KeyCode.numpadEnter, KeyCode.space].contains(event.keyCode) && KeyboardState.hasNoModifier(event) {
      if !event.isARepeat { onChoose() }
      return
    }
    super.keyDown(with: event)
  }

  override func accessibilityPerformPress() -> Bool {
    onChoose()
    return true
  }
}

private func animationKey(_ event: NSEvent, in sheet: NSWindow, arrow: (Int) -> Void, confirm: () -> Void) -> Bool {
  guard KeyboardState.hasNoModifier(event), !(sheet.firstResponder is NSButton) else { return false }
  switch event.keyCode {
  case KeyCode.right: arrow(1)
  case KeyCode.left: arrow(-1)
  case KeyCode.down: arrow(Int.max)
  case KeyCode.up: arrow(Int.min)
  case KeyCode.enter, KeyCode.numpadEnter:
    guard !(sheet.firstResponder is NSControl) else { return false }
    if !event.isARepeat { confirm() }
  default: return false
  }
  return true
}

extension Screen {
  public func chooseAnimation(in window: NSWindow?) {
    let context = self.context
    let all = OccasionAnimation.allCases
    var chosen = context.settings.state.animation
    var sheet: QuestionSheet?
    var options: [AnimationOptionView] = []
    let width: CGFloat = 860
    let inner = width - Spacing.large * 2
    let gapSize: CGFloat = 12
    let columns = min(max(Int(inner / 180), 1), 4)
    let optionWidth = (inner - gapSize * CGFloat(columns - 1)) / CGFloat(columns)
    let scroll: NSScrollView
    let choose = { (animation: OccasionAnimation) in
      chosen = animation
      for option in options { option.isChosen = option.animation == animation }
      if let shown = options.first(where: { $0.animation == animation }), let clip = shown.enclosingScrollView {
        let frame = shown.convert(shown.bounds, to: clip.documentView)
        let visible = clip.contentView.bounds
        let target = frame.midY - visible.height / 2
        clip.reveal(top: max(0, target), bottom: target + visible.height)
      }
    }
    options = all.map { animation in
      let option = AnimationOptionView(context: context, animation: animation, isChosen: animation == chosen) { choose(animation) }
      option.widthAnchor.constraint(equalToConstant: optionWidth).isActive = true
      return option
    }
    let grid = WrapView(spacing: gapSize, items: options)
    scroll = hiddenScroll(grid)
    let fit = scroll.heightAnchor.constraint(equalTo: grid.heightAnchor)
    fit.priority = .defaultLow
    fit.isActive = true
    scroll.heightAnchor.constraint(lessThanOrEqualToConstant: 460).isActive = true
    let cancel = AppButton("Cancelar", kind: .outlined) { sheet?.close() }
    let confirm = { [weak context] in
      _ = context?.animation.show(chosen)
      sheet?.close()
    }
    let put = AppButton("Poner", kind: .filled, onPress: confirm)
    let created = QuestionSheet(
      icon: .party, title: "Animaciones", detail: "Se mueven sobre el fondo y detrás del texto, hasta que las quites.", content: scroll,
      actions: [cancel, put], width: width)
    created.setAccessibilityIdentifier("animations")
    let arrow = { (step: Int) in
      let distance = step == Int.max ? columns : step == Int.min ? -columns : step
      guard let index = all.firstIndex(of: chosen) else { return }
      let next = index + distance
      if next >= 0 && next < all.count { choose(all[next]) }
    }
    created.onKey = { [weak created] event in
      guard let created = created else { return false }
      return animationKey(event, in: created, arrow: arrow, confirm: confirm)
    }
    created.onCancel = { sheet?.close() }
    sheet = created
    created.present(over: window, palette: (window as? PaletteHost)?.palette ?? .dark) {
      sheet = nil
      options = []
    }
    _ = created.makeFirstResponder(nil)
  }
}
