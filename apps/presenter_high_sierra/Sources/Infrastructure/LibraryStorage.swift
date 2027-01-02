import Core

public final class LibraryStorage {
  public let database: LibraryDatabase
  public let songs: SongRepository
  public let announcements: AnnouncementRepository
  public let servicePlan: ServicePlanRepository
  public let session: SessionStore
  public let settings: SettingsStore

  public init(_ database: LibraryDatabase) {
    self.database = database
    songs = SQLiteSongRepository(database)
    announcements = SQLiteAnnouncementRepository(database)
    servicePlan = SQLiteServicePlanRepository(database)
    session = SQLiteSessionStore(database)
    settings = SQLiteSettingsStore(database)
  }

  public static func inFile(_ path: String) -> LibraryStorage { LibraryStorage(.inFile(path)) }

  public static func inMemory() -> LibraryStorage { LibraryStorage(.inMemory()) }

  public func close() -> Deferred<Void> { database.close() }
}
