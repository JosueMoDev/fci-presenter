public struct SongMatch: Hashable {
  public let song: Song
  public let lineIndex: Int?
  public let isSimilar: Bool

  public init(song: Song, lineIndex: Int? = nil, isSimilar: Bool = false) {
    self.song = song
    self.lineIndex = lineIndex
    self.isSimilar = isSimilar
  }
}
