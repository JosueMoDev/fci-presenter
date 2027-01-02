import Core

public final class SQLiteAnnouncementRepository: AnnouncementRepository {
  private let database: LibraryDatabase

  public init(_ database: LibraryDatabase) {
    self.database = database
  }

  public func watchAll() -> Feed<[Announcement]> {
    Feed { [weak self] feed in
      guard let self = self else { return }
      let load = { [weak self, weak feed] in
        self?.unfinished().onValue { feed?.send($0) }
      }
      feed.keep(self.database.changes.listen { tables in if tables.contains(.announcements) { load() } })
      load()
    }
  }

  public func find(_ id: String) -> Deferred<Announcement?> {
    database.read { connection in
      try connection.query("SELECT * FROM announcement_rows WHERE id = ?", [.text(id)]).first.map(
        SQLiteAnnouncementRepository.fromRow)
    }
  }

  public func save(_ announcement: Announcement) -> Deferred<Void> {
    database.write([.announcements]) { connection in
      try connection.upsert(
        .announcements, keys: ["id": .text(announcement.id)],
        values: ["title": .text(announcement.title), "body": .text(announcement.text)])
    }
  }

  public func delete(_ id: String) -> Deferred<Void> {
    database.write([.announcements, .serviceItems]) { connection in
      try connection.execute("DELETE FROM announcement_rows WHERE id = ?", [.text(id)])
      try connection.removeFromService(ContentOrigin(module: Announcement.module, id: id))
    }
  }

  private func unfinished() -> Deferred<[Announcement]> {
    database.read { connection in
      try connection.query("SELECT * FROM announcement_rows WHERE is_finished = 0").map(
        SQLiteAnnouncementRepository.fromRow
      ).enumerated().sorted { one, other in
        let order = one.element.title.lowercased().compareCodeUnits(other.element.title.lowercased())
        return order != 0 ? order < 0 : one.offset < other.offset
      }.map { $0.element }
    }
  }

  private static func fromRow(_ row: SQLRow) -> Announcement {
    Announcement(id: row.text("id"), title: row.text("title"), text: row.text("body"))
  }
}
