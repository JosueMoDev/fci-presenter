public struct Song: Hashable {
  public static let module = "songs"

  public let id: String
  public let title: String
  public let lyrics: String
  public let artists: [String]
  public let genres: [String]
  public let topics: [String]

  public init(
    id: String, title: String, lyrics: String, artists: [String] = [], genres: [String] = [],
    topics: [String] = []
  ) {
    self.id = id
    self.title = title
    self.lyrics = lyrics
    self.artists = artists
    self.genres = genres
    self.topics = topics
  }

  public func toProjectable() -> ProjectableContent {
    ProjectableContent(
      origin: ContentOrigin(module: Song.module, id: id), title: title, fragments: lineFragments(lyrics))
  }
}
