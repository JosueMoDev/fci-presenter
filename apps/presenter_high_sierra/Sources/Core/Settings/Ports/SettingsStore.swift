public protocol SettingsStore: AnyObject {
  func load() -> Deferred<AppSettings>

  func save(_ settings: AppSettings) -> Deferred<Void>
}
