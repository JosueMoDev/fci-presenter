import AppKit
import Core

public enum OutputStyle {
  public static let marginFactor: CGFloat = 0.05
  public static let maxLineHeightFactor: CGFloat = 0.15
  public static let maxReferenceLineHeightFactor: CGFloat = 0.05
  public static let referenceGapFactor: CGFloat = 0.03
  public static let referenceToTextRatio: CGFloat = 0.6
  public static let lineHeight: CGFloat = 1.2
  private static let shadowOffsetFactor: CGFloat = 0.04
  private static let shadowBlurFactor: CGFloat = 0.12
  private static let haloBlurFactors: [CGFloat] = [0.06, 0.14, 0.3]

  public static let warmLine = NSColor(hex: 0xFFFF_B457)
  public static let red = NSColor(hex: 0xFFFF_5247)
  public static let black = NSColor(hex: 0xFF00_0000)

  public static func font(_ size: CGFloat, _ theme: ProjectionTheme) -> NSFont {
    let bold = theme.thickness == .bold
    if theme.family == .serif { return ReadingStyle.font(size, bold: bold) }
    return .systemFont(ofSize: size, weight: bold ? .bold : .regular)
  }

  public static func colorOf(_ tone: TextTone) -> NSColor {
    switch tone {
    case .white: return NSColor(hex: 0xFFFF_FFFF)
    case .cream: return NSColor(hex: 0xFFFF_F1CC)
    case .lilac: return NSColor(hex: 0xFFE9_E0FF)
    }
  }

  public static func scaleOf(_ scale: TextScale) -> CGFloat {
    switch scale {
    case .large: return 1
    case .medium: return 0.8
    case .small: return 0.6
    }
  }

  public static func alignOf(_ placement: TextPlacement) -> NSTextAlignment {
    placement == .center ? .center : .justified
  }

  public static func text(_ size: CGFloat, _ theme: ProjectionTheme = ProjectionTheme()) -> TextLook {
    TextLook(
      font: font(size, theme), color: colorOf(theme.tone), lineHeight: lineHeight,
      shadows: theme.hasShadow
        ? [TextShadow(color: NSColor(hex: 0xCC00_0000), offset: size * shadowOffsetFactor, blur: size * shadowBlurFactor)]
        : [])
  }

  public static func ending(_ size: CGFloat, _ theme: ProjectionTheme) -> TextLook {
    text(size, theme.with(hasShadow: false)).with(color: red)
  }

  public static func endingHalo(_ size: CGFloat, _ theme: ProjectionTheme) -> TextLook {
    ending(size, theme).with(
      shadows: haloBlurFactors.map { TextShadow(color: NSColor(hex: 0xE600_0000), offset: 0, blur: size * $0) })
  }
}

public func outputUnitOf(_ screen: CGSize) -> CGFloat { min(screen.width, screen.height * 16 / 9) }

public func largestThat(_ fits: (CGFloat) -> Bool, wanted: CGFloat, precision: CGFloat = 0.25) -> CGFloat {
  if fits(wanted) { return wanted }
  return largestBetween(fits, from: 0, to: wanted, precision: precision)
}

public func largestBetween(_ fits: (CGFloat) -> Bool, from: CGFloat, to: CGFloat, precision: CGFloat) -> CGFloat {
  var fitting = from
  var overflowing = to
  while overflowing - fitting > precision {
    let candidate = (fitting + overflowing) / 2
    if fits(candidate) { fitting = candidate } else { overflowing = candidate }
  }
  return fitting
}
