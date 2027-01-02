import Core
import Foundation

final class FakeSongRepository: SongRepository {
  var saved: [Song] = []
  var failsSaving = false

  func search(_ query: String, _ listener: @escaping (Result<[SongMatch], Error>) -> Void) -> Subscription { Subscription {} }

  func find(_ id: String) -> Deferred<Song?> { .value(saved.first { $0.id == id }) }

  func all() -> Deferred<[Song]> { .value(saved) }

  func save(_ song: Song) -> Deferred<Void> {
    if failsSaving { return .failure(StorageDown()) }
    saved.append(song)
    return .value(())
  }

  func addAll(_ songs: [Song]) -> Deferred<Void> {
    saved += songs
    return .value(())
  }

  func delete(_ id: String) -> Deferred<Void> { .value(()) }

  func backgrounds() -> Deferred<[String: SongBackground]> { .value([:]) }

  func saveBackgrounds(_ backgrounds: [String: SongBackground?]) -> Deferred<Void> { .value(()) }
}

final class FakeAnnouncementRepository: AnnouncementRepository {
  var saved: [Announcement] = []
  var failsSaving = false

  func watchAll() -> Feed<[Announcement]> { Feed() }

  func find(_ id: String) -> Deferred<Announcement?> { .value(saved.first { $0.id == id }) }

  func save(_ announcement: Announcement) -> Deferred<Void> {
    if failsSaving { return .failure(StorageDown()) }
    saved.append(announcement)
    return .value(())
  }

  func delete(_ id: String) -> Deferred<Void> { .value(()) }
}
