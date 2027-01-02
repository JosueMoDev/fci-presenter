import AppKit

public enum Spacing {
  public static let small: CGFloat = 8
  public static let medium: CGFloat = 16
  public static let large: CGFloat = 24
  public static let controlHeight: CGFloat = 38
  public static let tallControlHeight: CGFloat = 44
  public static let controlRadius: CGFloat = 10
  public static let panelRadius: CGFloat = 14
}

public let appName = "FCI PRESENTER"

public func lineCountLabel(_ count: Int) -> String { count == 1 ? "1 línea" : "\(count) líneas" }
