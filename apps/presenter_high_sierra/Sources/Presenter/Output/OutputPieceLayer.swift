import AppKit
import QuartzCore

open class OutputPieceLayer: CALayer {
  public let shade = ShadeLayer()
  public let words = PaintedLayer()

  public override init() {
    super.init()
    isGeometryFlipped = true
    actions = quietActions
    addSublayer(shade)
    addSublayer(words)
  }

  public override init(layer: Any) {
    super.init(layer: layer)
  }

  public required init?(coder: NSCoder) { nil }

  open override var contentsScale: CGFloat {
    didSet {
      shade.contentsScale = contentsScale
      words.contentsScale = contentsScale
      words.setNeedsDisplay()
    }
  }

  open override func layoutSublayers() {
    super.layoutSublayers()
    withoutAnimation {
      shade.frame = bounds
      words.frame = bounds
      arrange(bounds.size)
    }
  }

  open func arrange(_ screen: CGSize) {}

  public func refresh() {
    setNeedsLayout()
    words.setNeedsDisplay()
  }
}

public struct TextPiece {
  public let text: NSAttributedString
  public let frame: CGRect
  public let shadows: [TextShadow]

  public func draw() { TextPainter.draw(text, in: frame, shadows: shadows) }
}
