import AppKit

public final class SampleCard: NSControl, PaletteObserver {
  public var onPress: (() -> Void)?
  public var isSelected: Bool { didSet { refresh() } }
  private let label: AppLabel
  private let check = IconView(.check, size: 18)

  public init(label text: String, isSelected: Bool, sample: NSView, onPress: @escaping () -> Void) {
    self.isSelected = isSelected
    self.onPress = onPress
    label = AppLabel(text, font: AppFont.semibold(14))
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    focusRingType = .none
    let footer = row([label, spacer(), check], spacing: Spacing.small)
    let content = stretchedColumn([sample, footer])
    footer.edgeInsets = NSEdgeInsets(top: Spacing.small, left: Spacing.small, bottom: Spacing.small, right: Spacing.small)
    pin(content, .all(2))
    wantsLayer = true
    layer?.cornerRadius = Spacing.controlRadius
    layer?.masksToBounds = true
    setAccessibilityRole(.radioButton)
    setAccessibilityLabel(text)
    refresh()
  }

  public required init?(coder: NSCoder) { nil }

  public override var acceptsFirstResponder: Bool { true }

  public override var canBecomeKeyView: Bool { true }

  public override var isFlipped: Bool { true }

  public override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    refresh()
  }

  public func paletteDidChange() { refresh() }

  public override func mouseDown(with event: NSEvent) {
    window?.makeFirstResponder(self)
    onPress?()
  }

  public override func keyDown(with event: NSEvent) {
    let activates = [KeyCode.enter, KeyCode.numpadEnter, KeyCode.space].contains(event.keyCode)
    guard activates, !event.isARepeat else { return super.keyDown(with: event) }
    onPress?()
  }

  public override func draw(_ dirtyRect: NSRect) {
    let shape = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: Spacing.controlRadius, yRadius: Spacing.controlRadius)
    (isSelected ? palette.accentSurface : palette.raised).setFill()
    shape.fill()
    (isSelected ? palette.accent : palette.border).setStroke()
    shape.lineWidth = 2
    shape.stroke()
  }

  private func refresh() {
    let color: (Palette) -> NSColor = { [weak self] palette in
      self?.isSelected == true ? palette.accent : palette.text
    }
    label.color = color
    check.color = color
    check.isHidden = !isSelected
    setAccessibilitySelected(isSelected)
    needsDisplay = true
  }
}
