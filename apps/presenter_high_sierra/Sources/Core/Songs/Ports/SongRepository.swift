public protocol SongRepository: AnyObject {
  func search(_ query: String, _ listener: @escaping (Result<[SongMatch], Error>) -> Void) -> Subscription

  func find(_ id: String) -> Deferred<Song?>

  func all() -> Deferred<[Song]>

  func save(_ song: Song) -> Deferred<Void>

  func addAll(_ songs: [Song]) -> Deferred<Void>

  func delete(_ id: String) -> Deferred<Void>

  func backgrounds() -> Deferred<[String: SongBackground]>

  func saveBackgrounds(_ backgrounds: [String: SongBackground?]) -> Deferred<Void>
}
