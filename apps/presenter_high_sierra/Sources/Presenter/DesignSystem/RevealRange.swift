import AppKit

public func revealRange(_ scroll: NSScrollView, top: CGFloat, bottom: CGFloat) {
  guard let document = scroll.documentView else { return }
  let clip = scroll.contentView
  let pixels = clip.bounds.minY
  let lowest = bottom - clip.bounds.height
  let target: CGFloat
  if pixels > top {
    target = top
  } else if pixels < lowest {
    target = lowest
  } else {
    target = pixels
  }
  let maximum = max(0, document.frame.height - clip.bounds.height)
  clip.scroll(to: NSPoint(x: clip.bounds.minX, y: min(max(target, 0), maximum)))
  scroll.reflectScrolledClipView(clip)
}
