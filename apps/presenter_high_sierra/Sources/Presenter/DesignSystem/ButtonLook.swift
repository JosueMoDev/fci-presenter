import AppKit

public enum ButtonKind {
  case filled
  case outlined
  case text
  case icon
}

public struct ButtonLook {
  public var background: NSColor?
  public var foreground: NSColor
  public var border: NSColor?
  public var borderWidth: CGFloat = 1
  public var font: NSFont = AppFont.regular(14)
  public var height: CGFloat = Spacing.controlHeight
  public var minWidth: CGFloat = 0
  public var padding: CGFloat = 24
  public var radius: CGFloat = Spacing.controlRadius
  public var iconSize: CGFloat = 18
  public var gap: CGFloat = Spacing.small
  public var alignsLeft = false
  public var underline: NSColor?

  public init(background: NSColor?, foreground: NSColor, border: NSColor? = nil) {
    self.background = background
    self.foreground = foreground
    self.border = border
  }

  public static func of(_ kind: ButtonKind, _ palette: Palette) -> ButtonLook {
    switch kind {
    case .filled:
      return ButtonLook(background: palette.accent, foreground: palette.onAccent)
    case .outlined:
      return ButtonLook(background: palette.raised, foreground: palette.text, border: palette.border)
    case .text:
      var look = ButtonLook(background: nil, foreground: palette.accent)
      look.padding = 12
      return look
    case .icon:
      var look = ButtonLook(background: nil, foreground: palette.mutedText)
      look.padding = 8
      look.height = 40
      look.minWidth = 40
      look.radius = 20
      look.iconSize = 24
      return look
    }
  }

  public static func choice(_ palette: Palette, isSelected: Bool, height: CGFloat = Spacing.controlHeight) -> ButtonLook {
    var look = ButtonLook(
      background: isSelected ? palette.accentSurface : palette.raised, foreground: palette.text,
      border: isSelected ? palette.accent : palette.border)
    look.borderWidth = isSelected ? 2 : 1
    look.font = AppFont.medium(13)
    look.padding = 12
    look.height = height
    return look
  }
}
