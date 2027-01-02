import AppKit

public final class WrapView: FlippedView {
  private let spacing: CGFloat
  private let runSpacing: CGFloat
  private var items: [NSView] = []
  private var arrangedHeight: CGFloat = 0

  public init(spacing: CGFloat, runSpacing: CGFloat? = nil, items: [NSView] = []) {
    self.spacing = spacing
    self.runSpacing = runSpacing ?? spacing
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
    needsLayout = true
    invalidateIntrinsicContentSize()
  }

  public override var intrinsicContentSize: NSSize {
    NSSize(width: NSView.noIntrinsicMetric, height: arrangedHeight)
  }

  public override func layout() {
    super.layout()
    let height = arrange(bounds.width)
    if height != arrangedHeight {
      arrangedHeight = height
      invalidateIntrinsicContentSize()
    }
  }

  private func arrange(_ width: CGFloat) -> CGFloat {
    guard width > 0 else { return 0 }
    var lines: [[(NSView, NSSize)]] = []
    var used = CGFloat.infinity
    for view in items where !view.isHidden {
      let fitting = view.fittingSize
      let size = NSSize(width: min(ceil(fitting.width), width), height: ceil(fitting.height))
      if used + spacing + size.width > width {
        lines.append([])
        used = -spacing
      }
      lines[lines.count - 1].append((view, size))
      used += spacing + size.width
    }
    var top: CGFloat = 0
    for line in lines {
      if top > 0 { top += runSpacing }
      let height = line.map { $0.1.height }.max() ?? 0
      var left: CGFloat = 0
      for (view, size) in line {
        view.frame = NSRect(x: left, y: top + (height - size.height) / 2, width: size.width, height: size.height)
        left += size.width + spacing
      }
      top += height
    }
    return top
  }
}
