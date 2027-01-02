import Core

public final class SQLiteSessionStore: SessionStore {
  private static let rowId: Int64 = 1

  private let database: LibraryDatabase

  public init(_ database: LibraryDatabase) {
    self.database = database
  }

  public func load() -> Deferred<Session?> {
    database.read { connection in
      guard let row = try connection.query("SELECT data FROM session_rows WHERE id = ?", [.int(SQLiteSessionStore.rowId)]).first
      else { return nil }
      guard let json = JSON.parse(text: row.text("data")), json.object != nil else {
        throw FormatError("Invalid session")
      }
      return try Session(json: json)
    }
  }

  public func save(_ session: Session) -> Deferred<Void> {
    database.write([.session]) { connection in
      try connection.upsert(.session, keys: ["id": .int(SQLiteSessionStore.rowId)], values: ["data": .text(session.toJson().text)])
    }
  }
}
