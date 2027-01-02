import AppKit

public final class SteppedSlider: NSControl, PaletteObserver, DrawsOwnFocus {
  public static let trackAreaHeight: CGFloat = 40
  private static let thumbRadius: CGFloat = 13
  private static let trackHeight: CGFloat = 6
  private static let stopSize: CGFloat = 4
  private static let labelGap: CGFloat = 6
  private static let labelHeight: CGFloat = 18

  public let count: Int
  public private(set) var index: Int
  private let initialIndex: Int
  private let labelOf: (Int) -> String
  public var onChanged: ((Int) -> Void)?

  public init(count: Int, index: Int, initialIndex: Int, labelOf: @escaping (Int) -> String, onChanged: @escaping (Int) -> Void) {
    self.count = max(2, count)
    self.index = index
    self.initialIndex = initialIndex
    self.labelOf = labelOf
    self.onChanged = onChanged
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    heightAnchor.constraint(
      equalToConstant: SteppedSlider.trackAreaHeight + SteppedSlider.stopSize + SteppedSlider.labelGap + SteppedSlider.labelHeight
    ).isActive = true
    setAccessibilityRole(.slider)
    setAccessibilityValue(labelOf(index))
  }

  public required init?(coder: NSCoder) { nil }

  public override var isFlipped: Bool { true }

  public override var acceptsFirstResponder: Bool { true }

  public override var canBecomeKeyView: Bool { true }

  public func paletteDidChange() { needsDisplay = true }

  public override func becomeFirstResponder() -> Bool {
    needsDisplay = true
    return super.becomeFirstResponder()
  }

  public override func resignFirstResponder() -> Bool {
    needsDisplay = true
    return super.resignFirstResponder()
  }

  public func setIndex(_ value: Int) {
    let clamped = min(max(0, value), count - 1)
    guard clamped != index else { return }
    index = clamped
    setAccessibilityValue(labelOf(clamped))
    needsDisplay = true
    onChanged?(clamped)
  }

  public override func keyDown(with event: NSEvent) {
    switch event.keyCode {
    case KeyCode.left, KeyCode.down: setIndex(index - 1)
    case KeyCode.right, KeyCode.up: setIndex(index + 1)
    case KeyCode.home: setIndex(0)
    case KeyCode.end: setIndex(count - 1)
    default: super.keyDown(with: event)
    }
  }

  public override func mouseDown(with event: NSEvent) {
    window?.makeFirstResponder(self)
    follow(event)
  }

  public override func mouseDragged(with event: NSEvent) { follow(event) }

  public override func accessibilityPerformIncrement() -> Bool {
    setIndex(index + 1)
    return true
  }

  public override func accessibilityPerformDecrement() -> Bool {
    setIndex(index - 1)
    return true
  }

  public override func draw(_ dirtyRect: NSRect) {
    let radius = SteppedSlider.thumbRadius
    let step = (bounds.width - radius * 2) / CGFloat(count - 1)
    let centerY = SteppedSlider.trackAreaHeight / 2
    let thumbX = radius + step * CGFloat(index)
    let track = NSRect(x: 0, y: centerY - SteppedSlider.trackHeight / 2, width: bounds.width, height: SteppedSlider.trackHeight)
    let rounded = SteppedSlider.trackHeight / 2
    palette.border.setFill()
    NSBezierPath(roundedRect: track, xRadius: rounded, yRadius: rounded).fill()
    palette.accent.setFill()
    NSBezierPath(roundedRect: NSRect(x: 0, y: track.minY, width: thumbX, height: track.height), xRadius: rounded, yRadius: rounded).fill()
    if window?.firstResponder === self {
      palette.accent.withAlphaComponent(0.3).setFill()
      NSBezierPath(ovalIn: NSRect(x: thumbX - centerY, y: 0, width: centerY * 2, height: centerY * 2)).fill()
    }
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowBlurRadius = 2
    shadow.shadowOffset = NSSize(width: 0, height: -1)
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.3)
    shadow.set()
    NSColor.white.setFill()
    NSBezierPath(ovalIn: NSRect(x: thumbX - radius, y: centerY - radius, width: radius * 2, height: radius * 2)).fill()
    NSGraphicsContext.restoreGraphicsState()
    drawStops(step)
    drawLabel(thumbX)
  }

  private func drawStops(_ step: CGFloat) {
    let size = SteppedSlider.stopSize
    for stop in 0..<count {
      let x = SteppedSlider.thumbRadius + step * CGFloat(stop) - size / 2
      (stop == initialIndex ? palette.text : palette.mutedText.withAlphaComponent(0.7)).setFill()
      NSBezierPath(ovalIn: NSRect(x: x, y: SteppedSlider.trackAreaHeight, width: size, height: size)).fill()
    }
  }

  private func drawLabel(_ thumbX: CGFloat) {
    let style = NSMutableParagraphStyle()
    style.alignment = .center
    let top = SteppedSlider.trackAreaHeight + SteppedSlider.stopSize + SteppedSlider.labelGap
    (labelOf(index) as NSString).draw(
      in: NSRect(x: thumbX - 30, y: top, width: 60, height: SteppedSlider.labelHeight),
      withAttributes: [.font: AppFont.semibold(13), .foregroundColor: palette.text, .paragraphStyle: style])
  }

  private func follow(_ event: NSEvent) {
    let point = convert(event.locationInWindow, from: nil)
    let step = (bounds.width - SteppedSlider.thumbRadius * 2) / CGFloat(count - 1)
    guard step > 0 else { return }
    setIndex(Int(((point.x - SteppedSlider.thumbRadius) / step).rounded()))
  }
}
