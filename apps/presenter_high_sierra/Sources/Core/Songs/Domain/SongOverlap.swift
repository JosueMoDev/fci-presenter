public struct PhraseSpan: Hashable {
  public let start: Int
  public let length: Int
}

public struct SongOverlap {
  public let song: Song
  public let labels: [String]
  public let phrase: PhraseSpan?

  public init(song: Song, labels: [String], phrase: PhraseSpan? = nil) {
    self.song = song
    self.labels = labels
    self.phrase = phrase
  }
}
