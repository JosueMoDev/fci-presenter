import AppKit

public enum AppFont {
  public static func regular(_ size: CGFloat) -> NSFont { .systemFont(ofSize: size, weight: .regular) }

  public static func medium(_ size: CGFloat) -> NSFont { .systemFont(ofSize: size, weight: .medium) }

  public static func semibold(_ size: CGFloat) -> NSFont { .systemFont(ofSize: size, weight: .semibold) }

  public static func bold(_ size: CGFloat) -> NSFont { .systemFont(ofSize: size, weight: .bold) }

  public static func digits(_ size: CGFloat, weight: NSFont.Weight = .regular) -> NSFont {
    .monospacedDigitSystemFont(ofSize: size, weight: weight)
  }

  public static let body = regular(14)
  public static let title = regular(22)
  public static let label = regular(13)
}

public enum ReadingStyle {
  public static let family = "Georgia"

  public static func font(_ size: CGFloat, bold: Bool = false) -> NSFont {
    let base = NSFont(name: family, size: size) ?? .systemFont(ofSize: size)
    return bold ? NSFontManager.shared.convert(base, toHaveTrait: .boldFontMask) : base
  }

  public static let textSize: CGFloat = 20
  public static let textLineHeight: CGFloat = 1.8
  public static let titleSize: CGFloat = 36
  public static let headingSize: CGFloat = 22
  public static let verseNumberSize: CGFloat = 16
}
