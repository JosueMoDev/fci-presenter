import AppKit

public struct Insets {
  public let top: CGFloat
  public let left: CGFloat
  public let bottom: CGFloat
  public let right: CGFloat

  public init(top: CGFloat = 0, left: CGFloat = 0, bottom: CGFloat = 0, right: CGFloat = 0) {
    self.top = top
    self.left = left
    self.bottom = bottom
    self.right = right
  }

  public static func all(_ value: CGFloat) -> Insets { Insets(top: value, left: value, bottom: value, right: value) }

  public static func symmetric(horizontal: CGFloat = 0, vertical: CGFloat = 0) -> Insets {
    Insets(top: vertical, left: horizontal, bottom: vertical, right: horizontal)
  }

  public static let zero = Insets()
}

public func column(_ views: [NSView], spacing: CGFloat = 0, alignment: NSLayoutConstraint.Attribute = .leading)
  -> NSStackView
{
  let stack = NSStackView(views: views)
  stack.orientation = .vertical
  stack.spacing = spacing
  stack.alignment = alignment
  stack.translatesAutoresizingMaskIntoConstraints = false
  stack.setHuggingPriority(.defaultLow, for: .horizontal)
  stack.detachesHiddenViews = true
  return stack
}

public func row(_ views: [NSView], spacing: CGFloat = 0, alignment: NSLayoutConstraint.Attribute = .centerY)
  -> NSStackView
{
  let stack = NSStackView(views: views)
  stack.orientation = .horizontal
  stack.spacing = spacing
  stack.alignment = alignment
  stack.translatesAutoresizingMaskIntoConstraints = false
  stack.detachesHiddenViews = true
  return stack
}

public func stretchedColumn(_ views: [NSView], spacing: CGFloat = 0) -> NSStackView {
  let stack = column(views, spacing: spacing, alignment: .leading)
  for view in views {
    view.leadingAnchor.constraint(equalTo: stack.leadingAnchor).isActive = true
    view.trailingAnchor.constraint(equalTo: stack.trailingAnchor).isActive = true
  }
  return stack
}

public func spacer(minimum: CGFloat = 0) -> NSView {
  let view = NSView()
  view.translatesAutoresizingMaskIntoConstraints = false
  view.setContentHuggingPriority(NSLayoutConstraint.Priority(1), for: .horizontal)
  view.setContentHuggingPriority(NSLayoutConstraint.Priority(1), for: .vertical)
  view.widthAnchor.constraint(greaterThanOrEqualToConstant: minimum).isActive = true
  return view
}

public func gap(_ size: CGFloat) -> NSView {
  let view = NSView()
  view.translatesAutoresizingMaskIntoConstraints = false
  view.widthAnchor.constraint(equalToConstant: size).isActive = true
  view.heightAnchor.constraint(equalToConstant: size).isActive = true
  return view
}

extension NSView {
  @discardableResult
  public func pin(_ child: NSView, _ insets: Insets = .zero) -> NSView {
    child.translatesAutoresizingMaskIntoConstraints = false
    if child.superview !== self { addSubview(child) }
    NSLayoutConstraint.activate([
      child.topAnchor.constraint(equalTo: topAnchor, constant: insets.top),
      child.leadingAnchor.constraint(equalTo: leadingAnchor, constant: insets.left),
      bottomAnchor.constraint(equalTo: child.bottomAnchor, constant: insets.bottom),
      trailingAnchor.constraint(equalTo: child.trailingAnchor, constant: insets.right),
    ])
    return child
  }

  public func center(_ child: NSView) {
    child.translatesAutoresizingMaskIntoConstraints = false
    if child.superview !== self { addSubview(child) }
    NSLayoutConstraint.activate([
      child.centerXAnchor.constraint(equalTo: centerXAnchor), child.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
  }

  public func fixed(width: CGFloat? = nil, height: CGFloat? = nil) -> Self {
    translatesAutoresizingMaskIntoConstraints = false
    if let width = width { widthAnchor.constraint(equalToConstant: width).isActive = true }
    if let height = height { heightAnchor.constraint(equalToConstant: height).isActive = true }
    return self
  }

  public func removeAllSubviews() {
    for child in subviews { child.removeFromSuperview() }
  }
}

open class FlippedView: NSView {
  open override var isFlipped: Bool { true }
}
