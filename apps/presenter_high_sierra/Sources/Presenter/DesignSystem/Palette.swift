import AppKit

public struct Palette: Equatable {
  public let isDark: Bool
  public let background: NSColor
  public let panel: NSColor
  public let raised: NSColor
  public let border: NSColor
  public let fieldBorder: NSColor
  public let text: NSColor
  public let mutedText: NSColor
  public let accent: NSColor
  public let onAccent: NSColor
  public let accentSurface: NSColor
  public let positive: NSColor
  public let danger: NSColor
  public let focus: NSColor

  public static let dark = Palette(
    isDark: true, background: NSColor(hex: 0xFF0A_0C10), panel: NSColor(hex: 0xFF14_161C),
    raised: NSColor(hex: 0xFF1D_2028), border: NSColor(hex: 0xFF26_2A33), fieldBorder: NSColor(hex: 0xFF8D_929D),
    text: NSColor(hex: 0xFFF1_F2F5), mutedText: NSColor(hex: 0xFF8D_929D), accent: NSColor(hex: 0xFFA7_8BFA),
    onAccent: NSColor(hex: 0xFF1B_1033), accentSurface: NSColor(hex: 0xFF27_2040), positive: NSColor(hex: 0xFF7F_D1AE),
    danger: NSColor(hex: 0xFFFF_5247), focus: NSColor(hex: 0xFFFF_C145))

  public static let light = Palette(
    isDark: false, background: NSColor(hex: 0xFFF3_EFE9), panel: NSColor(hex: 0xFFFD_FBF8),
    raised: NSColor(hex: 0xFFEC_E6DD), border: NSColor(hex: 0xFFDD_D5C9), fieldBorder: NSColor(hex: 0xFF8A_8073),
    text: NSColor(hex: 0xFF26_221E), mutedText: NSColor(hex: 0xFF61_5A51), accent: NSColor(hex: 0xFF6B_46C1),
    onAccent: NSColor(hex: 0xFFFF_FFFF), accentSurface: NSColor(hex: 0xFFEA_E2F7), positive: NSColor(hex: 0xFF1F_6B4A),
    danger: NSColor(hex: 0xFFC6_2828), focus: NSColor(hex: 0xFFB4_5309))

  public var appearance: NSAppearance? { NSAppearance(named: isDark ? .vibrantDark : .aqua) }
}
