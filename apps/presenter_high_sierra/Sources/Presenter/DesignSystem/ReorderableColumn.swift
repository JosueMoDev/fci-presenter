import AppKit

public final class ReorderableColumn: FlippedView {
  private static let dragDistance: CGFloat = 4

  private let stack = NSStackView()
  private let indicator = BoxView { BoxLook(fill: $0.accent, radius: 1) }
  private let floating = NSImageView()
  private var rows: [NSView] = []
  public var isEnabled = true
  public var onReorder: ((Int, Int) -> Void)?

  public init(spacing: CGFloat) {
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    stack.orientation = .vertical
    stack.alignment = .leading
    stack.spacing = spacing
    stack.translatesAutoresizingMaskIntoConstraints = false
    _ = pin(stack)
    indicator.translatesAutoresizingMaskIntoConstraints = true
    indicator.isHidden = true
    floating.isHidden = true
    floating.alphaValue = 0.85
    addSubview(indicator)
    addSubview(floating)
  }

  public required init?(coder: NSCoder) { nil }

  public func setRows(_ next: [NSView]) {
    rows.forEach { $0.removeFromSuperview() }
    rows = next.enumerated().map { index, row in
      let handle = DragHandle(row: row) { [weak self] down in self?.track(index, down) ?? .untracked }
      stack.addArrangedSubview(handle)
      handle.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
      return handle
    }
  }

  private func track(_ index: Int, _ down: NSEvent) -> DragOutcome {
    guard isEnabled, rows.count > 1, let window = window else { return .untracked }
    let start = convert(down.locationInWindow, from: nil)
    var isDragging = false
    var target = index
    var release: NSEvent?
    while let event = window.nextEvent(matching: [.leftMouseDragged, .leftMouseUp]) {
      let point = convert(event.locationInWindow, from: nil)
      if event.type == .leftMouseUp {
        release = event
        break
      }
      if !isDragging && hypot(point.x - start.x, point.y - start.y) < ReorderableColumn.dragDistance { continue }
      if !isDragging {
        isDragging = true
        lift(rows[index])
      }
      target = targetFor(point.y)
      follow(point.y - start.y, rows[index], target)
      _ = autoscroll(with: event)
    }
    guard isDragging else { return release.map { .clicked($0) } ?? .untracked }
    floating.isHidden = true
    indicator.isHidden = true
    rows[index].alphaValue = 1
    let destination = target > index ? target - 1 : target
    if destination != index { onReorder?(index, destination) }
    return .dragged
  }

  private func lift(_ row: NSView) {
    let bounds = row.bounds
    if let bitmap = row.bitmapImageRepForCachingDisplay(in: bounds) {
      row.cacheDisplay(in: bounds, to: bitmap)
      let image = NSImage(size: bounds.size)
      image.addRepresentation(bitmap)
      floating.image = image
    }
    floating.frame = row.frame
    floating.isHidden = false
    row.alphaValue = 0.3
  }

  private func targetFor(_ y: CGFloat) -> Int {
    for (index, row) in rows.enumerated() where y < row.frame.midY { return index }
    return rows.count
  }

  private func follow(_ offset: CGFloat, _ row: NSView, _ target: Int) {
    var frame = row.frame
    frame.origin.y += offset
    floating.frame = frame
    let y: CGFloat
    if target < rows.count {
      y = rows[target].frame.minY - stack.spacing / 2
    } else {
      y = (rows.last?.frame.maxY ?? 0) + stack.spacing / 2
    }
    indicator.frame = NSRect(x: 0, y: y - 1, width: bounds.width, height: 2)
    indicator.isHidden = false
  }
}

enum DragOutcome {
  case dragged
  case clicked(NSEvent)
  case untracked
}

final class DragHandle: FlippedView {
  private let track: (NSEvent) -> DragOutcome
  private weak var pressed: NSView?

  init(row: NSView, track: @escaping (NSEvent) -> DragOutcome) {
    self.track = track
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    _ = pin(row)
  }

  required init?(coder: NSCoder) { nil }

  override func hitTest(_ point: NSPoint) -> NSView? {
    guard let hit = super.hitTest(point) else { return nil }
    return hit is NSControl || hit is NSText ? hit : self
  }

  override func mouseDown(with event: NSEvent) {
    let point = superview.map { $0.convert(event.locationInWindow, from: nil) } ?? .zero
    let inner = super.hitTest(point).flatMap { $0 === self ? nil : $0 }
    switch track(event) {
    case .dragged:
      pressed = nil
    case .clicked(let up):
      inner?.mouseDown(with: event)
      inner?.mouseUp(with: up)
      pressed = nil
    case .untracked:
      pressed = inner
      inner?.mouseDown(with: event)
    }
  }

  override func mouseUp(with event: NSEvent) {
    pressed?.mouseUp(with: event)
    pressed = nil
  }
}
