import AppKit
import QuartzCore

public final class PaintedLayer: CALayer {
  public var painter: ((CGRect) -> Void)? { didSet { setNeedsDisplay() } }

  public override init() {
    super.init()
    needsDisplayOnBoundsChange = true
    actions = quietActions
  }

  public override init(layer: Any) {
    super.init(layer: layer)
  }

  public required init?(coder: NSCoder) { nil }

  public override func draw(in context: CGContext) {
    guard let paint = painter else { return }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: true)
    context.translateBy(x: 0, y: bounds.height)
    context.scaleBy(x: 1, y: -1)
    paint(bounds)
    NSGraphicsContext.restoreGraphicsState()
  }
}

public let quietActions: [String: CAAction] = [
  "bounds": NSNull(), "position": NSNull(), "contents": NSNull(), "opacity": NSNull(), "hidden": NSNull(),
  "sublayers": NSNull(), "transform": NSNull(), "backgroundColor": NSNull(), "colors": NSNull(),
  "onOrderIn": NSNull(), "onOrderOut": NSNull(), "frame": NSNull(), "path": NSNull(),
]

public func withoutAnimation(_ change: () -> Void) {
  CATransaction.begin()
  CATransaction.setDisableActions(true)
  change()
  CATransaction.commit()
}

public enum TextPainter {
  public static func draw(_ text: NSAttributedString, in rect: CGRect, shadows: [TextShadow]) {
    guard text.length > 0 else { return }
    if shadows.isEmpty {
      text.draw(with: rect, options: [.usesLineFragmentOrigin])
      return
    }
    for shade in shadows {
      NSGraphicsContext.saveGraphicsState()
      let shadow = NSShadow()
      shadow.shadowColor = shade.color
      shadow.shadowOffset = NSSize(width: 0, height: -shade.offset)
      shadow.shadowBlurRadius = shade.blur
      shadow.set()
      text.draw(with: rect, options: [.usesLineFragmentOrigin])
      NSGraphicsContext.restoreGraphicsState()
    }
  }
}

public final class ShadeLayer: CALayer {
  public override init() {
    super.init()
    actions = quietActions
    shadowColor = NSColor.black.cgColor
    shadowOpacity = 0.5
    shadowOffset = .zero
  }

  public override init(layer: Any) {
    super.init(layer: layer)
  }

  public required init?(coder: NSCoder) { nil }

  public func show(around rect: CGRect?, screenHeight: CGFloat) {
    guard let rect = rect else {
      isHidden = true
      return
    }
    isHidden = false
    let blur = screenHeight * 0.06
    let spread = screenHeight * 0.07
    let area = rect.insetBy(dx: -spread, dy: -spread)
    shadowRadius = blur / 2
    shadowPath = CGPath(
      roundedRect: area, cornerWidth: min(blur + spread, area.width / 2), cornerHeight: min(blur + spread, area.height / 2),
      transform: nil)
  }
}
