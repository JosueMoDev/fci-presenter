import AppKit
import QuartzCore

public final class OutputBackgroundLayer: CALayer {
  public static let fadeDuration: CFTimeInterval = 1.5

  private let previous = CALayer()
  private let gradient = CAGradientLayer()
  private let picture = CALayer()
  private var shownStyle: OutputBackgroundStyle?
  private var image: CGImage?
  private var hasShown = false

  public override init() {
    super.init()
    actions = quietActions
    for layer in [previous, gradient, picture] {
      layer.actions = quietActions
      layer.contentsGravity = .resizeAspectFill
      layer.masksToBounds = true
      addSublayer(layer)
    }
  }

  public override init(layer: Any) {
    super.init(layer: layer)
  }

  public required init?(coder: NSCoder) { nil }

  public override func layoutSublayers() {
    super.layoutSublayers()
    withoutAnimation { [previous, gradient, picture].forEach { $0.frame = bounds } }
  }

  public func show(style next: OutputBackgroundStyle, image nextImage: CGImage?, fades: Bool) {
    let imageChanged = hasShown && nextImage !== image
    let oldStyle = shownStyle
    let oldImage = image
    shownStyle = next
    image = nextImage
    withoutAnimation {
      next.apply(to: gradient)
      picture.contents = nextImage
      picture.isHidden = nextImage == nil
      gradient.isHidden = nextImage != nil
    }
    hasShown = true
    guard imageChanged, fades else {
      if imageChanged { clearPrevious() }
      return
    }
    withoutAnimation {
      previous.removeAllAnimations()
      if let oldImage = oldImage {
        previous.contents = oldImage
        previous.sublayers?.forEach { $0.removeFromSuperlayer() }
      } else {
        previous.contents = nil
        let oldGradient = CAGradientLayer()
        oldGradient.frame = bounds
        oldGradient.actions = quietActions
        (oldStyle ?? next).apply(to: oldGradient)
        previous.sublayers?.forEach { $0.removeFromSuperlayer() }
        previous.addSublayer(oldGradient)
      }
      previous.isHidden = false
    }
    let shown = nextImage == nil ? gradient : picture
    let fade = CABasicAnimation(keyPath: "opacity")
    fade.fromValue = 0
    fade.toValue = 1
    fade.duration = OutputBackgroundLayer.fadeDuration
    CATransaction.begin()
    CATransaction.setCompletionBlock { [weak self] in self?.clearPrevious() }
    shown.add(fade, forKey: "fade")
    CATransaction.commit()
  }

  private func clearPrevious() {
    withoutAnimation {
      previous.isHidden = true
      previous.contents = nil
      previous.sublayers?.forEach { $0.removeFromSuperlayer() }
    }
  }
}

public final class TextScrimLayer: CAGradientLayer {
  public override init() {
    super.init()
    actions = quietActions
    startPoint = CGPoint(x: 0.5, y: 0)
    endPoint = CGPoint(x: 0.5, y: 1)
  }

  public override init(layer: Any) {
    super.init(layer: layer)
  }

  public required init?(coder: NSCoder) { nil }

  public func show(_ factor: Double) {
    let edge = NSColor(hex: 0xA600_0000)
    let center = NSColor(hex: 0xC200_0000)
    let faded = { (color: NSColor) in color.withAlphaComponent(color.alphaComponent * CGFloat(factor)).cgColor }
    withoutAnimation { colors = [faded(edge), faded(center), faded(edge)] }
  }
}
