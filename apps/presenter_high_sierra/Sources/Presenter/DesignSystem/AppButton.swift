import AppKit

open class AppButton: NSButton, PaletteObserver {
  public var onPress: (() -> Void)?
  public var look: (Palette) -> ButtonLook { didSet { refresh() } }
  public var icon: AppIcon? { didSet { refresh() } }
  public var customImage: NSImage? { didSet { refresh() } }
  public var sample: ((Palette) -> NSImage)? { didSet { refresh() } }
  public var isSelected = false { didSet { if isSelected != oldValue { refresh() } } }
  public var showsIconAfterTitle = false { didSet { refresh() } }
  public var isTall = false { didSet { refresh() } }
  private var isHovered = false
  private var isPressed = false
  private var hoverArea: NSTrackingArea?

  public init(_ title: String = "", kind: ButtonKind = .outlined, icon: AppIcon? = nil, onPress: (() -> Void)? = nil) {
    look = { ButtonLook.of(kind, $0) }
    self.icon = icon
    self.onPress = onPress
    super.init(frame: .zero)
    self.title = title
    isBordered = false
    setButtonType(.momentaryPushIn)
    focusRingType = .none
    target = self
    action = #selector(pressed)
    translatesAutoresizingMaskIntoConstraints = false
    setAccessibilityLabel(title.isEmpty ? nil : title)
  }

  public required init?(coder: NSCoder) { nil }

  public func setTitle(_ text: String) {
    title = text
    setAccessibilityLabel(text)
    refresh()
  }

  open override var acceptsFirstResponder: Bool { isEnabled }

  open override var canBecomeKeyView: Bool { isEnabled && !isHiddenOrHasHiddenAncestor }

  open override var isFlipped: Bool { true }

  open override var isEnabled: Bool { didSet { refresh() } }

  open override var intrinsicContentSize: NSSize {
    let current = look(palette)
    let height = isTall ? max(current.height, Spacing.tallControlHeight) : current.height
    var width = current.padding * 2
    let label = titleSize(current)
    if hasImage { width += imageWidth(current) }
    if hasImage && label.width > 0 { width += current.gap }
    width += label.width
    if !hasImage && label.width == 0 { width = height }
    return NSSize(width: max(current.minWidth, ceil(width)), height: height)
  }

  public func paletteDidChange() { refresh() }

  open override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    refresh()
  }

  open override func updateTrackingAreas() {
    super.updateTrackingAreas()
    if let old = hoverArea { removeTrackingArea(old) }
    let area = NSTrackingArea(
      rect: bounds, options: [.mouseEnteredAndExited, .activeInKeyWindow, .inVisibleRect], owner: self, userInfo: nil)
    addTrackingArea(area)
    hoverArea = area
  }

  open override func mouseEntered(with event: NSEvent) {
    isHovered = true
    needsDisplay = true
  }

  open override func mouseExited(with event: NSEvent) {
    isHovered = false
    needsDisplay = true
  }

  open override func mouseDown(with event: NSEvent) {
    guard isEnabled else { return }
    isPressed = true
    needsDisplay = true
    super.mouseDown(with: event)
    isPressed = false
    needsDisplay = true
  }

  open override func keyDown(with event: NSEvent) {
    let activates = [KeyCode.enter, KeyCode.numpadEnter, KeyCode.space].contains(event.keyCode)
    guard activates, KeyboardState.hasNoModifier(event), isEnabled else { return super.keyDown(with: event) }
    if !event.isARepeat { performClick(nil) }
  }

  open override func draw(_ dirtyRect: NSRect) {
    let current = look(palette)
    let alpha: CGFloat = isEnabled ? 1 : 0.38
    let inset = (current.border != nil ? current.borderWidth : 0) / 2
    let shape = NSBezierPath(
      roundedRect: bounds.insetBy(dx: inset, dy: inset), xRadius: current.radius, yRadius: current.radius)
    if let background = current.background {
      background.withAlphaComponent(background.alphaComponent * (isEnabled ? 1 : 0.5)).setFill()
      shape.fill()
    }
    if isEnabled && (isHovered || isPressed) {
      current.foreground.withAlphaComponent(isPressed ? 0.12 : 0.08).setFill()
      shape.fill()
    }
    if let border = current.border {
      border.withAlphaComponent(border.alphaComponent * alpha).setStroke()
      shape.lineWidth = current.borderWidth
      shape.stroke()
    }
    drawContent(current, color: current.foreground.withAlphaComponent(alpha))
  }

  @objc private func pressed() { onPress?() }

  private var hasImage: Bool { icon != nil || customImage != nil || sample != nil }

  private func imageWidth(_ current: ButtonLook) -> CGFloat { sample.map { ceil($0(palette).size.width) } ?? current.iconSize }

  private func titleSize(_ current: ButtonLook) -> NSSize {
    title.isEmpty ? .zero : (title as NSString).size(withAttributes: [.font: current.font])
  }

  private func drawContent(_ current: ButtonLook, color: NSColor) {
    let label = titleSize(current)
    let available = bounds.width - current.padding * 2
    let imageWidth = hasImage ? self.imageWidth(current) : 0
    let gap = hasImage && label.width > 0 ? current.gap : 0
    let labelWidth = min(label.width, max(0, available - imageWidth - gap))
    var x = current.alignsLeft ? current.padding : (bounds.width - imageWidth - gap - labelWidth) / 2
    let drawImage = {
      if let sample = self.sample?(self.palette) {
        let size = sample.size
        sample.draw(
          in: NSRect(x: x, y: (self.bounds.height - size.height) / 2, width: size.width, height: size.height),
          from: .zero, operation: .sourceOver, fraction: self.isEnabled ? 1 : 0.38, respectFlipped: true, hints: nil)
        x += imageWidth + gap
        return
      }
      let image = self.customImage ?? self.icon?.tinted(color, size: current.iconSize)
      image?.draw(
        in: NSRect(x: x, y: (self.bounds.height - current.iconSize) / 2, width: current.iconSize, height: current.iconSize),
        from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
      x += imageWidth + gap
    }
    if !showsIconAfterTitle && hasImage { drawImage() }
    if labelWidth > 0 {
      let style = NSMutableParagraphStyle()
      style.lineBreakMode = .byTruncatingTail
      var attributes: [NSAttributedString.Key: Any] = [.font: current.font, .foregroundColor: color, .paragraphStyle: style]
      if let underline = current.underline {
        attributes[.underlineStyle] = NSUnderlineStyle.thick.rawValue
        attributes[.underlineColor] = underline
      }
      (title as NSString).draw(
        in: NSRect(x: x, y: (bounds.height - label.height) / 2, width: labelWidth, height: label.height),
        withAttributes: attributes)
      x += labelWidth + gap
    }
    if showsIconAfterTitle && hasImage { drawImage() }
  }

  private func refresh() {
    invalidateIntrinsicContentSize()
    setAccessibilitySelected(isSelected)
    needsDisplay = true
  }
}

public final class ChoiceButton: AppButton {
  public init(
    _ title: String, isSelected: Bool, height: CGFloat = Spacing.controlHeight, sample: ((Palette) -> NSImage)? = nil,
    onPress: @escaping () -> Void
  ) {
    super.init(title, kind: .outlined, onPress: onPress)
    self.sample = sample
    self.isSelected = isSelected
    look = { [weak self] palette in ButtonLook.choice(palette, isSelected: self?.isSelected ?? false, height: height) }
  }

  public required init?(coder: NSCoder) { nil }
}
