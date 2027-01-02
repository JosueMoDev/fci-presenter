public struct SongPlace: Equatable {
  public let rank: Int
  public let lineIndex: Int?

  public init(rank: Int, lineIndex: Int? = nil) {
    self.rank = rank
    self.lineIndex = lineIndex
  }
}

public final class SearchableSong {
  public let song: Song
  public let title: String
  public let artists: String
  public let labels: String
  public let lines: [String]
  public let lyrics: String
  private let names: String
  private let everything: String
  public let words: Set<String>
  private let nameWords: [String]
  private let lineWords: [[String]]

  public init(_ song: Song) {
    self.song = song
    let lines = projectableLines(song.lyrics).map(SearchableSong.searchable)
    title = SearchableSong.searchable(song.title)
    artists = SearchableSong.searchable(song.artists.joined(separator: " "))
    labels = SearchableSong.searchable((song.genres + song.topics).joined(separator: " "))
    self.lines = lines
    lyrics = lines.joined()
    names = title + artists
    everything = names + labels + lyrics
    words = Set(SearchableSong.wordsIn(everything))
    nameWords = SearchableSong.wordsIn(names)
    lineWords = lines.map(SearchableSong.wordsIn)
  }

  public func hasOneOfEach(_ groups: [Set<String>]) -> Bool {
    groups.allSatisfy { options in
      options.count < words.count ? options.contains { words.contains($0) } : words.contains { options.contains($0) }
    }
  }

  public func placeOf(_ words: [String]) -> SongPlace? {
    let phrase = " \(words.joined(separator: " "))"
    if title == phrase { return SongPlace(rank: 0) }
    if title.starts(withLiteral: phrase) { return SongPlace(rank: 1) }
    if title.contains(literal: phrase) { return SongPlace(rank: 2) }
    if artists.contains(literal: phrase) { return SongPlace(rank: 3) }
    let start = lyrics.indexOf(phrase)
    if start >= 0 { return SongPlace(rank: 4, lineIndex: lineAt(start)) }
    let starts = words.map { " \($0)" }
    let isIn = { (text: String, next: String) in
      starts.allSatisfy { text.contains(literal: $0) || next.contains(literal: $0) }
    }
    if isIn(names, "") { return SongPlace(rank: 5) }
    if !isIn(everything, "") { return nil }
    return placeInLines({ isIn(self.lines[$0], "") }, { isIn(self.lines[$0], self.lines[$0 + 1]) })
  }

  public func placeOfSimilar(_ similar: [Set<String>]) -> SongPlace? {
    let isIn = { (written: [String]) in similar.allSatisfy { options in written.contains { options.contains($0) } } }
    if !hasOneOfEach(similar) { return nil }
    if isIn(nameWords) { return SongPlace(rank: 5) }
    return placeInLines(
      { isIn(self.lineWords[$0]) }, { isIn(self.lineWords[$0] + self.lineWords[$0 + 1]) })
  }

  private func placeInLines(_ isInLine: (Int) -> Bool, _ isInLineAndNext: (Int) -> Bool) -> SongPlace {
    for index in lines.indices where isInLine(index) {
      return SongPlace(rank: 6, lineIndex: index)
    }
    var index = 0
    while index + 1 < lines.count {
      if isInLineAndNext(index) { return SongPlace(rank: 6, lineIndex: index) }
      index += 1
    }
    return SongPlace(rank: 7)
  }

  private func lineAt(_ place: Int) -> Int {
    var end = 0
    for (index, line) in lines.enumerated() {
      end += line.length
      if place < end { return index }
    }
    return lines.count - 1
  }

  private static func wordsIn(_ text: String) -> [String] {
    text.components(separatedBy: " ").filter { !$0.isEmpty }
  }

  private static func searchable(_ text: String) -> String {
    let words = searchWords(text)
    return words.isEmpty ? "" : " \(words.joined(separator: " "))"
  }
}
