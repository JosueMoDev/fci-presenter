import AppKit
import Core

public final class SystemAppearance {
  private static let styleKey = "AppleInterfaceStyle"
  private static let changed = Notification.Name("AppleInterfaceThemeChangedNotification")
  private var observer: NSObjectProtocol?
  public var onChange: (() -> Void)?

  public init() {
    observer = DistributedNotificationCenter.default().addObserver(forName: SystemAppearance.changed, object: nil, queue: .main) {
      [weak self] _ in self?.onChange?()
    }
  }

  deinit {
    if let observer = observer { DistributedNotificationCenter.default().removeObserver(observer) }
  }

  public var isDark: Bool { UserDefaults.standard.string(forKey: SystemAppearance.styleKey) == "Dark" }

  public func palette(for appearance: Appearance) -> Palette {
    switch appearance {
    case .light: return .light
    case .dark: return .dark
    case .system: return isDark ? .dark : .light
    }
  }
}
