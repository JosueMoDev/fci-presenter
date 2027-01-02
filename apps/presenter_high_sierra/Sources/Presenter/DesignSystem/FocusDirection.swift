import AppKit

public enum FocusDirection {
  case up, down, left, right

  public static func of(_ keyCode: UInt16) -> FocusDirection? {
    switch keyCode {
    case KeyCode.up: return .up
    case KeyCode.down: return .down
    case KeyCode.left: return .left
    case KeyCode.right: return .right
    default: return nil
    }
  }

  private var isVertical: Bool { self == .up || self == .down }

  public static func focusedView(in window: NSWindow) -> NSView? {
    if let editor = window.firstResponder as? NSTextView, editor.isFieldEditor { return editor.delegate as? NSView }
    return window.firstResponder as? NSView
  }

  public func move(in window: NSWindow) {
    guard let current = FocusDirection.focusedView(in: window), let root = window.contentView else { return }
    let from = current.convert(current.bounds, to: nil)
    let candidates = FocusDirection.keyViews(in: root).filter { $0 !== current && !$0.isDescendant(of: current) }
      .map { ($0, $0.convert($0.bounds, to: nil)) }
      .filter { isAhead($0.1, of: from) }
    let inBand = candidates.filter { overlaps($0.1, from) }
    let chosen = (inBand.isEmpty ? candidates : inBand).min { distance($0.1, from, inBand: !inBand.isEmpty) < distance($1.1, from, inBand: !inBand.isEmpty) }
    if let view = chosen?.0 { window.makeFirstResponder(view) }
  }

  private static func keyViews(in view: NSView) -> [NSView] {
    guard !view.isHidden else { return [] }
    let own: [NSView] = view.canBecomeKeyView && !view.visibleRect.isEmpty ? [view] : []
    return own + view.subviews.flatMap { keyViews(in: $0) }
  }

  private func isAhead(_ rect: NSRect, of from: NSRect) -> Bool {
    switch self {
    case .up: return rect.minY >= from.maxY - 0.5
    case .down: return rect.maxY <= from.minY + 0.5
    case .left: return rect.maxX <= from.minX + 0.5
    case .right: return rect.minX >= from.maxX - 0.5
    }
  }

  private func overlaps(_ rect: NSRect, _ from: NSRect) -> Bool {
    isVertical ? rect.maxX > from.minX && rect.minX < from.maxX : rect.maxY > from.minY && rect.minY < from.maxY
  }

  private func distance(_ rect: NSRect, _ from: NSRect, inBand: Bool) -> CGFloat {
    if inBand {
      switch self {
      case .up: return rect.minY - from.maxY
      case .down: return from.minY - rect.maxY
      case .left: return from.minX - rect.maxX
      case .right: return rect.minX - from.maxX
      }
    }
    return hypot(rect.midX - from.midX, rect.midY - from.midY)
  }
}
