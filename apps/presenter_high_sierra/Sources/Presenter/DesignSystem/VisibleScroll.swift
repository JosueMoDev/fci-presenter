import AppKit

public func visibleScroll(_ content: NSView, padding: Insets = .zero) -> NSScrollView {
  let scroll = NSScrollView()
  scroll.translatesAutoresizingMaskIntoConstraints = false
  scroll.hasVerticalScroller = true
  scroll.scrollerStyle = .legacy
  scroll.autohidesScrollers = false
  scroll.drawsBackground = false
  scroll.borderType = .noBorder
  let document = FlippedView()
  document.translatesAutoresizingMaskIntoConstraints = false
  document.pin(content, padding)
  scroll.documentView = document
  let clip = scroll.contentView
  NSLayoutConstraint.activate([
    document.topAnchor.constraint(equalTo: clip.topAnchor),
    document.leadingAnchor.constraint(equalTo: clip.leadingAnchor),
    document.trailingAnchor.constraint(equalTo: clip.trailingAnchor),
  ])
  return scroll
}

public func hiddenScroll(_ content: NSView, padding: Insets = .zero) -> NSScrollView {
  let scroll = visibleScroll(content, padding: padding)
  scroll.scrollerStyle = .overlay
  scroll.autohidesScrollers = true
  return scroll
}

extension NSScrollView {
  public func reveal(top: CGFloat, bottom: CGFloat) {
    let visible = contentView.bounds
    let lowest = bottom - visible.height
    var target = visible.minY
    if target > top { target = top } else if target < lowest { target = lowest }
    let maxOffset = max(0, (documentView?.frame.height ?? 0) - visible.height)
    contentView.scroll(to: NSPoint(x: visible.minX, y: min(max(0, target), maxOffset)))
    reflectScrolledClipView(contentView)
  }
}
