public final class SaveSong {
  private let repository: SongRepository

  public init(_ repository: SongRepository) {
    self.repository = repository
  }

  public func callAsFunction(
    title: String, lyrics: String, id: String? = nil, artists: [String] = [], genres: [String] = [],
    topics: [String] = []
  ) -> Deferred<Result<Song, SaveFailure>> {
    if title.isBlank { return .value(.failure(.missingTitle)) }
    if projectableLines(lyrics).isEmpty { return .value(.failure(.missingText)) }
    let song = Song(
      id: id ?? newId(), title: title.trimmed(), lyrics: lyrics.trimmed(), artists: distinctNames(artists),
      genres: distinctNames(genres), topics: distinctNames(topics))
    return repository.save(song).map { .success(song) }.recover { _ in .failure(.storage) }
  }
}
