import AppKit

public enum Mark {
  case shape(CGPath, fill: NSColor?, stroke: NSColor?, width: CGFloat, round: Bool)
  case box(CGRect, colors: [NSColor], radius: CGFloat, topOnly: Bool)
  case glow(center: CGPoint, radius: CGFloat, colors: [NSColor], stops: [CGFloat])

  public static func fill(_ path: CGPath, _ color: NSColor) -> Mark {
    .shape(path, fill: color, stroke: nil, width: 0, round: false)
  }

  public static func stroke(_ path: CGPath, _ color: NSColor, width: CGFloat, round: Bool = true) -> Mark {
    .shape(path, fill: nil, stroke: color, width: width, round: round)
  }

  public static func line(_ from: CGPoint, _ to: CGPoint, _ color: NSColor, width: CGFloat) -> Mark {
    let path = CGMutablePath()
    path.move(to: from)
    path.addLine(to: to)
    return stroke(path, color, width: width)
  }

  public static func circle(_ center: CGPoint, _ radius: CGFloat, _ color: NSColor) -> Mark {
    fill(CGPath(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2), transform: nil), color)
  }
}

public final class ShapeStage: CALayer {
  private var shapes: [CAShapeLayer] = []
  private var boxes: [CAGradientLayer] = []
  private var glows: [CALayer] = []
  private var glowImages: [String: CGImage] = [:]

  public override init() {
    super.init()
    isGeometryFlipped = true
    actions = quietActions
    masksToBounds = true
  }

  public override init(layer: Any) {
    super.init(layer: layer)
  }

  public required init?(coder: NSCoder) { nil }

  public func show(_ marks: [Mark]) {
    var shapeCount = 0
    var boxCount = 0
    var glowCount = 0
    withoutAnimation {
      for mark in marks {
        switch mark {
        case let .shape(path, fill, stroke, width, round):
          let layer = take(&shapes, shapeCount, CAShapeLayer.init)
          shapeCount += 1
          layer.path = path
          layer.fillColor = fill?.cgColor
          layer.strokeColor = stroke?.cgColor
          layer.lineWidth = width
          layer.lineCap = round ? .round : .butt
          layer.lineJoin = .round
        case let .box(rect, colors, radius, topOnly):
          let layer = take(&boxes, boxCount, CAGradientLayer.init)
          boxCount += 1
          layer.frame = rect
          layer.colors = colors.map { $0.cgColor }
          layer.cornerRadius = radius
          layer.maskedCorners = topOnly ? [.layerMinXMinYCorner, .layerMaxXMinYCorner] : [.layerMinXMinYCorner, .layerMaxXMinYCorner, .layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        case let .glow(center, radius, colors, stops):
          let layer = take(&glows, glowCount, CALayer.init)
          glowCount += 1
          layer.contents = glowImage(colors, stops)
          layer.frame = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        }
      }
      hideFrom(shapes, shapeCount)
      hideFrom(boxes, boxCount)
      hideFrom(glows, glowCount)
    }
  }

  private func take<Layer: CALayer>(_ pool: inout [Layer], _ index: Int, _ make: () -> Layer) -> Layer {
    if index < pool.count {
      pool[index].isHidden = false
      return pool[index]
    }
    let layer = make()
    layer.actions = quietActions
    layer.contentsScale = contentsScale
    addSublayer(layer)
    pool.append(layer)
    return layer
  }

  private func hideFrom(_ pool: [CALayer], _ count: Int) {
    for index in count..<pool.count where !pool[index].isHidden { pool[index].isHidden = true }
  }

  private func glowImage(_ colors: [NSColor], _ stops: [CGFloat]) -> CGImage? {
    let key = colors.map { $0.description }.joined() + stops.map { "\($0)" }.joined()
    if let known = glowImages[key] { return known }
    let side = 256
    guard
      let context = CGContext(
        data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
      let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors.map { $0.cgColor } as CFArray, locations: stops)
    else { return nil }
    let center = CGPoint(x: side / 2, y: side / 2)
    context.drawRadialGradient(gradient, startCenter: center, startRadius: 0, endCenter: center, endRadius: CGFloat(side / 2), options: [])
    let image = context.makeImage()
    if glowImages.count > 32 { glowImages.removeAll() }
    glowImages[key] = image
    return image
  }
}

public struct SeededRandom {
  private var state: UInt64

  public init(_ seed: Int) {
    state = UInt64(bitPattern: Int64(seed)) &+ 0x9E37_79B9_7F4A_7C15
  }

  public mutating func nextDouble() -> Double {
    state = state &+ 0x9E37_79B9_7F4A_7C15
    var value = state
    value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
    value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB
    value ^= value >> 31
    return Double(value >> 11) / Double(UInt64(1) << 53)
  }

  public mutating func nextInt(_ bound: Int) -> Int { min(bound - 1, Int(nextDouble() * Double(bound))) }
}

extension CGPath {
  public func transformed(_ transform: CGAffineTransform) -> CGPath {
    var copy = transform
    return self.copy(using: &copy) ?? self
  }
}
