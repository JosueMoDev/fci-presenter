import AppKit
import Core

public final class ClockRuler: NSControl, PaletteObserver, DrawsOwnFocus {
  private static let height: CGFloat = 64
  private static let inset: CGFloat = 10
  private static let labelStep = 5
  private static let tickTop: CGFloat = 20
  private static let tickBottom: CGFloat = 46
  private static let pointerTop: CGFloat = 50
  private static let pointerBottom: CGFloat = 59
  private static let pointerHalf: CGFloat = 7

  public var seconds = 0 { didSet { if !isDragging { needsDisplay = true } } }
  public var onChoose: ((Int) -> Void)? { didSet { needsDisplay = true } }
  private var isDragging = false
  private var dragged: Double = 0
  private var isFocused = false

  public init() {
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    heightAnchor.constraint(equalToConstant: ClockRuler.height).isActive = true
    setAccessibilityElement(true)
    setAccessibilityRole(.slider)
    setAccessibilityLabel("Minutos")
  }

  public required init?(coder: NSCoder) { nil }

  public override var isFlipped: Bool { true }

  public override var acceptsFirstResponder: Bool { onChoose != nil }

  public override var canBecomeKeyView: Bool { onChoose != nil }

  public func paletteDidChange() { needsDisplay = true }

  public override func becomeFirstResponder() -> Bool {
    isFocused = true
    needsDisplay = true
    return true
  }

  public override func resignFirstResponder() -> Bool {
    isFocused = false
    needsDisplay = true
    return true
  }

  private var maxMinutes: Double { Double(ServiceClock.maxMinutes) }

  private var minutes: Double {
    isDragging ? dragged : min(max(Double(seconds) / 60, 0), maxMinutes)
  }

  public override func accessibilityValue() -> Any? {
    let value = Int(minutes.rounded())
    return value == 1 ? "1 minuto" : "\(value) minutos"
  }

  public override func accessibilityPerformIncrement() -> Bool {
    choose(minutes.rounded() + 1)
    return true
  }

  public override func accessibilityPerformDecrement() -> Bool {
    choose(minutes.rounded() - 1)
    return true
  }

  public override func keyDown(with event: NSEvent) {
    guard onChoose != nil, KeyboardState.hasNoModifier(event) else { return super.keyDown(with: event) }
    switch event.keyCode {
    case KeyCode.right, KeyCode.up: choose(minutes.rounded() + 1)
    case KeyCode.left, KeyCode.down: choose(minutes.rounded() - 1)
    case KeyCode.home: choose(0)
    case KeyCode.end: choose(maxMinutes)
    default: super.keyDown(with: event)
    }
  }

  public override func mouseDown(with event: NSEvent) {
    guard onChoose != nil else { return }
    isDragging = true
    follow(event)
  }

  public override func mouseDragged(with event: NSEvent) {
    guard isDragging else { return }
    follow(event)
  }

  public override func mouseUp(with event: NSEvent) {
    guard isDragging else { return }
    isDragging = false
    choose(dragged)
  }

  private func follow(_ event: NSEvent) {
    let point = convert(event.locationInWindow, from: nil)
    let width = bounds.width - ClockRuler.inset * 2
    let value = (Double((point.x - ClockRuler.inset) / max(width, 1)) * maxMinutes).rounded()
    dragged = min(max(value, Double(ServiceClock.minMinutes)), maxMinutes)
    needsDisplay = true
  }

  private func choose(_ value: Double) {
    let chosen = min(max(Int(value.rounded()), ServiceClock.minMinutes), ServiceClock.maxMinutes)
    onChoose?(chosen)
  }

  public override func draw(_ dirtyRect: NSRect) {
    let active = palette.accent
    let muted = palette.accent.withAlphaComponent(0.35)
    let width = bounds.width - ClockRuler.inset * 2
    let positionOf = { (minute: Double) -> CGFloat in ClockRuler.inset + width * CGFloat(minute / self.maxMinutes) }
    let shown = minutes
    for minute in 0...ServiceClock.maxMinutes {
      let x = positionOf(Double(minute))
      let color = Double(minute) <= shown ? active : muted
      let tick = NSBezierPath()
      tick.move(to: NSPoint(x: x, y: ClockRuler.tickTop))
      tick.line(to: NSPoint(x: x, y: ClockRuler.tickBottom))
      tick.lineWidth = 2.5
      tick.lineCapStyle = .round
      color.setStroke()
      tick.stroke()
      if minute % ClockRuler.labelStep == 0 { label("\(minute)", x, color, isActive: color == active) }
    }
    let x = positionOf(shown)
    let pointer = NSBezierPath()
    pointer.move(to: NSPoint(x: x, y: ClockRuler.pointerTop))
    pointer.line(to: NSPoint(x: x + ClockRuler.pointerHalf, y: ClockRuler.pointerBottom))
    pointer.line(to: NSPoint(x: x - ClockRuler.pointerHalf, y: ClockRuler.pointerBottom))
    pointer.close()
    active.setFill()
    pointer.fill()
    if isFocused {
      let ring = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: Spacing.small, yRadius: Spacing.small)
      ring.lineWidth = 2
      palette.focus.setStroke()
      ring.stroke()
    }
  }

  private func label(_ text: String, _ x: CGFloat, _ color: NSColor, isActive: Bool) {
    let attributes: [NSAttributedString.Key: Any] = [
      .font: AppFont.medium(11), .foregroundColor: color.withAlphaComponent(isActive ? color.alphaComponent : color.alphaComponent * 0.7),
    ]
    let string = NSAttributedString(string: text, attributes: attributes)
    let size = string.size()
    string.draw(at: NSPoint(x: x - size.width / 2, y: 0))
  }
}
