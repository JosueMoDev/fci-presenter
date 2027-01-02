import AppKit

public struct BoxLook {
  public var fill: NSColor?
  public var border: NSColor?
  public var borderWidth: CGFloat = 1
  public var radius: CGFloat = 0
  public var isDashed = false

  public init(fill: NSColor? = nil, border: NSColor? = nil, radius: CGFloat = 0) {
    self.fill = fill
    self.border = border
    self.radius = radius
  }
}

open class BoxView: FlippedView, PaletteObserver {
  public var look: (Palette) -> BoxLook { didSet { needsDisplay = true } }

  public init(_ look: @escaping (Palette) -> BoxLook) {
    self.look = look
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
  }

  public required init?(coder: NSCoder) { nil }

  public func paletteDidChange() { needsDisplay = true }

  open override func draw(_ dirtyRect: NSRect) {
    let current = look(palette)
    let inset = current.border == nil ? 0 : current.borderWidth / 2
    let shape = NSBezierPath(
      roundedRect: bounds.insetBy(dx: inset, dy: inset), xRadius: current.radius, yRadius: current.radius)
    if let fill = current.fill {
      fill.setFill()
      shape.fill()
    }
    if let border = current.border {
      border.setStroke()
      shape.lineWidth = current.borderWidth
      if current.isDashed { shape.setLineDash([4, 4], count: 2, phase: 0) }
      shape.stroke()
    }
  }

  public static func panelCard() -> BoxView {
    let card = BoxView { BoxLook(fill: $0.panel, border: $0.border, radius: Spacing.panelRadius) }
    card.wantsLayer = true
    card.layer?.cornerRadius = Spacing.panelRadius
    card.layer?.masksToBounds = true
    return card
  }

  public static func inset(_ content: NSView) -> BoxView {
    let box = BoxView { BoxLook(fill: $0.background, border: $0.border, radius: Spacing.controlRadius) }
    box.pin(content, .all(15))
    return box
  }

  public static func dashed(color: @escaping (Palette) -> NSColor, radius: CGFloat) -> BoxView {
    BoxView { palette in
      var look = BoxLook(border: color(palette), radius: radius)
      look.isDashed = true
      return look
    }
  }
}

public final class IconView: NSView, PaletteObserver {
  public var icon: AppIcon? { didSet { needsDisplay = true } }
  public var color: (Palette) -> NSColor { didSet { needsDisplay = true } }
  private let size: CGFloat

  public init(_ icon: AppIcon?, size: CGFloat = 24, color: @escaping (Palette) -> NSColor = { $0.text }) {
    self.icon = icon
    self.size = size
    self.color = color
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    widthAnchor.constraint(equalToConstant: size).isActive = true
    heightAnchor.constraint(equalToConstant: size).isActive = true
  }

  public required init?(coder: NSCoder) { nil }

  public func paletteDidChange() { needsDisplay = true }

  public override func draw(_ dirtyRect: NSRect) {
    icon?.tinted(color(palette), size: size).draw(in: bounds)
  }
}

public func iconTile(_ icon: AppIcon, size: CGFloat) -> NSView {
  let tile = BoxView { BoxLook(fill: $0.accentSurface, radius: Spacing.controlRadius) }
  _ = tile.fixed(width: size, height: size)
  tile.center(IconView(icon, size: 24) { $0.accent })
  return tile
}
