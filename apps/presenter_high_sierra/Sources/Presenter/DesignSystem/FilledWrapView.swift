import AppKit

public final class FilledWrapView: FlippedView {
  public var spacing: CGFloat { didSet { relayout() } }
  public var isFirstWider: Bool { didSet { relayout() } }
  private var items: [NSView] = []
  private var arrangedHeight: CGFloat = 0

  public init(spacing: CGFloat, isFirstWider: Bool = false, items: [NSView] = []) {
    self.spacing = spacing
    self.isFirstWider = isFirstWider
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    setItems(items)
  }

  public required init?(coder: NSCoder) { nil }

  public func setItems(_ views: [NSView]) {
    items.forEach { $0.removeFromSuperview() }
    items = views
    for view in views {
      view.translatesAutoresizingMaskIntoConstraints = true
      addSubview(view)
    }
    relayout()
  }

  public override var intrinsicContentSize: NSSize {
    NSSize(width: NSView.noIntrinsicMetric, height: arrangedHeight)
  }

  public override func layout() {
    super.layout()
    let height = arrange(bounds.width, place: true)
    if height != arrangedHeight {
      arrangedHeight = height
      invalidateIntrinsicContentSize()
    }
  }

  private func relayout() {
    needsLayout = true
    invalidateIntrinsicContentSize()
  }

  private func arrange(_ width: CGFloat, place: Bool) -> CGFloat {
    guard width > 0 else { return 0 }
    var top: CGFloat = 0
    for line in lines(width) {
      if top > 0 { top += spacing }
      var left: CGFloat = 0
      var height: CGFloat = 0
      for (view, itemWidth) in fill(line, width) {
        let itemHeight = view.fittingSize.height
        if place { view.frame = NSRect(x: left, y: top, width: itemWidth, height: itemHeight) }
        left += itemWidth + spacing
        height = max(height, itemHeight)
      }
      top += height
    }
    return top
  }

  private func lines(_ width: CGFloat) -> [[(NSView, CGFloat)]] {
    var result: [[(NSView, CGFloat)]] = []
    var used = CGFloat.infinity
    for view in items where !view.isHidden {
      let natural = min(ceil(view.fittingSize.width), width)
      if used + spacing + natural > width {
        result.append([])
        used = -spacing
      }
      result[result.count - 1].append((view, natural))
      used += spacing + natural
    }
    return result
  }

  private func fill(_ line: [(NSView, CGFloat)], _ width: CGFloat) -> [(NSView, CGFloat)] {
    let available = width - spacing * CGFloat(line.count - 1)
    let natural = line.reduce(0) { $0 + $1.1 }
    if isFirstWider, let first = line.first, first.0 === items.first(where: { !$0.isHidden }) {
      return [(first.0, first.1 + available - natural)] + line.dropFirst()
    }
    let equal = available / CGFloat(line.count)
    if line.allSatisfy({ $0.1 <= equal }) { return line.map { ($0.0, equal) } }
    let extra = (available - natural) / CGFloat(line.count)
    return line.map { ($0.0, $0.1 + extra) }
  }
}
