import Core

public final class SQLiteSettingsStore: SettingsStore {
  private static let rowId: Int64 = 3

  private let database: LibraryDatabase

  public init(_ database: LibraryDatabase) {
    self.database = database
  }

  public func load() -> Deferred<AppSettings> {
    database.read { connection in
      guard let row = try connection.query("SELECT data FROM session_rows WHERE id = ?", [.int(SQLiteSettingsStore.rowId)]).first
      else { return AppSettings() }
      guard let json = JSON.parse(text: row.text("data")), json.object != nil else {
        throw FormatError("Invalid settings")
      }
      return AppSettings(json: json)
    }
  }

  public func save(_ settings: AppSettings) -> Deferred<Void> {
    database.write([.session]) { connection in
      try connection.upsert(.session, keys: ["id": .int(SQLiteSettingsStore.rowId)], values: ["data": .text(settings.toJson().text)])
    }
  }
}
