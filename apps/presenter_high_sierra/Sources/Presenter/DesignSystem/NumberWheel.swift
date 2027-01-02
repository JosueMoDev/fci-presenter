import AppKit
import QuartzCore

public final class NumberWheel: NSControl, PaletteObserver, DrawsOwnFocus {
  public static let rowHeight: CGFloat = 44
  public static let visibleRows = 5
  public static let height = rowHeight * CGFloat(visibleRows)
  private static let scrollStep: CGFloat = 20
  private static let throwSeconds: CGFloat = 0.12
  private static let numberWidth: CGFloat = 56
  private static let unitWidth: CGFloat = 44
  private static let centerSize: CGFloat = 30
  private static let sideSize: CGFloat = 22
  private static let turn: TimeInterval = 0.18
  private static let typingPause: TimeInterval = 1.5

  public private(set) var value: Int
  private let count: Int
  private let unit: String
  public var onChanged: ((Int) -> Void)?
  private var position: CGFloat
  private var shown: CGFloat
  private var scrolled: CGFloat = 0
  private var typedAt: TimeInterval?
  private var animation: Timer?
  private var dragStart: (y: CGFloat, position: CGFloat, time: TimeInterval)?
  private var lastDrag: (y: CGFloat, time: TimeInterval)?

  public init(value: Int, count: Int, unit: String, label: String, onChanged: @escaping (Int) -> Void) {
    self.value = value
    self.count = count
    self.unit = unit
    self.onChanged = onChanged
    position = CGFloat(value)
    shown = CGFloat(value)
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    heightAnchor.constraint(equalToConstant: NumberWheel.height).isActive = true
    widthAnchor.constraint(greaterThanOrEqualToConstant: NumberWheel.numberWidth + NumberWheel.unitWidth + 6).isActive = true
    setAccessibilityRole(.incrementor)
    setAccessibilityLabel(label)
    setAccessibilityValue("\(value)")
  }

  public required init?(coder: NSCoder) { nil }

  deinit { animation?.invalidate() }

  public override var isFlipped: Bool { true }

  public override var acceptsFirstResponder: Bool { true }

  public override var canBecomeKeyView: Bool { true }

  public func paletteDidChange() { needsDisplay = true }

  public func setValue(_ newValue: Int) {
    guard newValue != valueAt(position) else { return }
    position = CGFloat(newValue)
    shown = position
    value = newValue
    needsDisplay = true
  }

  public override func becomeFirstResponder() -> Bool {
    typedAt = nil
    needsDisplay = true
    return super.becomeFirstResponder()
  }

  public override func resignFirstResponder() -> Bool {
    typedAt = nil
    needsDisplay = true
    return super.resignFirstResponder()
  }

  public override func accessibilityPerformIncrement() -> Bool {
    turnBy(1)
    return true
  }

  public override func accessibilityPerformDecrement() -> Bool {
    turnBy(-1)
    return true
  }

  public override func keyDown(with event: NSEvent) {
    guard KeyboardState.hasNoModifier(event) else { return super.keyDown(with: event) }
    if let character = event.characters, let digit = Int(character) {
      type(digit, event.timestamp)
      return
    }
    typedAt = nil
    switch event.keyCode {
    case KeyCode.down: turnBy(1)
    case KeyCode.up: turnBy(-1)
    case KeyCode.right: window?.selectKeyView(following: self)
    case KeyCode.left: window?.selectKeyView(preceding: self)
    default: super.keyDown(with: event)
    }
  }

  public override func scrollWheel(with event: NSEvent) {
    scrolled -= event.scrollingDeltaY * (event.hasPreciseScrollingDeltas ? 1 : NumberWheel.scrollStep)
    let rows = Int(scrolled / NumberWheel.scrollStep)
    guard rows != 0 else { return }
    scrolled = 0
    turnBy(min(max(rows, -NumberWheel.visibleRows), NumberWheel.visibleRows))
  }

  public override func mouseDown(with event: NSEvent) {
    window?.makeFirstResponder(self)
    let y = convert(event.locationInWindow, from: nil).y
    dragStart = (y, position, event.timestamp)
    lastDrag = (y, event.timestamp)
  }

  public override func mouseDragged(with event: NSEvent) {
    guard let start = dragStart else { return }
    let y = convert(event.locationInWindow, from: nil).y
    lastDrag = (y, event.timestamp)
    animation?.invalidate()
    moveTo(start.position - (y - start.y) / NumberWheel.rowHeight, animated: false)
  }

  public override func mouseUp(with event: NSEvent) {
    guard let start = dragStart else { return }
    dragStart = nil
    let y = convert(event.locationInWindow, from: nil).y
    if abs(y - start.y) < 3 {
      turnBy(rowsFromCenter(y))
      return
    }
    let previous = lastDrag ?? (y, start.time)
    let elapsed = max(0.001, event.timestamp - previous.time)
    let velocity = (y - previous.y) / CGFloat(elapsed)
    moveTo((position - velocity / NumberWheel.rowHeight * NumberWheel.throwSeconds).rounded(), animated: true)
  }

  public override func draw(_ dirtyRect: NSRect) {
    NSBezierPath(rect: bounds).setClip()
    let reach = NumberWheel.visibleRows / 2 + 1
    let center = Int(shown.rounded())
    for row in (center - reach)...(center + reach) {
      let top = NumberWheel.rowHeight * (CGFloat(row) - shown + CGFloat(reach) - 1)
      drawNumber(row, distance: abs(CGFloat(row) - shown), top: top)
    }
    if window?.firstResponder === self {
      palette.focus.setStroke()
      let ring = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: Spacing.controlRadius, yRadius: Spacing.controlRadius)
      ring.lineWidth = 2
      ring.stroke()
    }
  }

  private func drawNumber(_ row: Int, distance: CGFloat, top: CGFloat) {
    let closeness = max(0, 1 - distance)
    let fade = distance <= 1 ? 1 : max(0.35, 1 - (distance - 1) * 0.5)
    let size = NumberWheel.sideSize + (NumberWheel.centerSize - NumberWheel.sideSize) * closeness
    let color = palette.mutedText.blended(to: palette.text, closeness).withAlphaComponent(fade)
    let right = NSMutableParagraphStyle()
    right.alignment = .right
    let number = "\(((row % count) + count) % count)" as NSString
    let numberFont = AppFont.digits(size)
    let numberHeight = numberFont.boundingRectForFont.height
    let totalWidth = NumberWheel.numberWidth + 6 + NumberWheel.unitWidth
    let left = (bounds.width - totalWidth) / 2
    number.draw(
      in: NSRect(x: left, y: top + (NumberWheel.rowHeight - numberHeight) / 2, width: NumberWheel.numberWidth, height: numberHeight),
      withAttributes: [.font: numberFont, .foregroundColor: color, .paragraphStyle: right])
    guard distance < 0.5 else { return }
    let unitFont = AppFont.semibold(14)
    let unitHeight = unitFont.boundingRectForFont.height
    (unit as NSString).draw(
      in: NSRect(x: left + NumberWheel.numberWidth + 6, y: top + (NumberWheel.rowHeight - unitHeight) / 2, width: NumberWheel.unitWidth, height: unitHeight),
      withAttributes: [.font: unitFont, .foregroundColor: palette.text])
  }

  private func rowsFromCenter(_ y: CGFloat) -> Int {
    min(max(Int(floor(y / NumberWheel.rowHeight)), 0), NumberWheel.visibleRows - 1) - NumberWheel.visibleRows / 2
  }

  private func valueAt(_ at: CGFloat) -> Int { ((Int(at.rounded()) % count) + count) % count }

  private func turnBy(_ rows: Int) { moveTo(CGFloat(Int(position.rounded()) + rows), animated: true) }

  private func moveTo(_ next: CGFloat, animated: Bool) {
    let before = valueAt(position)
    position = next
    if animated { animate() } else {
      shown = next
      needsDisplay = true
    }
    let current = valueAt(next)
    value = current
    setAccessibilityValue("\(current)")
    if current != before { onChanged?(current) }
  }

  private func animate() {
    animation?.invalidate()
    let from = shown
    let target = position
    let started = CACurrentMediaTime()
    animation = Timer.scheduledTimer(withTimeInterval: 1.0 / 60, repeats: true) { [weak self] timer in
      guard let self = self else { return timer.invalidate() }
      let progress = min(1, CGFloat((CACurrentMediaTime() - started) / NumberWheel.turn))
      let eased = 1 - (1 - progress) * (1 - progress)
      self.shown = from + (target - from) * eased
      self.needsDisplay = true
      if progress >= 1 { timer.invalidate() }
    }
  }

  private func type(_ digit: Int, _ now: TimeInterval) {
    let isSecond = typedAt.map { now - $0 < NumberWheel.typingPause } ?? false
    let both = value * 10 + digit
    let joins = isSecond && value < 10 && both < count
    typedAt = joins ? nil : now
    moveTo(CGFloat(joins ? both : digit), animated: true)
  }
}
