public struct SongIndex {
  private static let minSimilarLength = 4

  private let songs: [SearchableSong]
  private let vocabulary: Set<String>

  private init(songs: [SearchableSong], vocabulary: Set<String>) {
    self.songs = songs
    self.vocabulary = vocabulary
  }

  public static let empty = SongIndex(songs: [], vocabulary: [])

  public static func of(_ songs: [Song]) -> SongIndex { from(songs.map(SearchableSong.init)) }

  private static func from(_ songs: [SearchableSong]) -> SongIndex {
    let sorted = songs.enumerated().sorted { one, other in
      let order = one.element.title.compareCodeUnits(other.element.title)
      return order != 0 ? order < 0 : one.offset < other.offset
    }.map { $0.element }
    return SongIndex(songs: sorted, vocabulary: Set(songs.flatMap { $0.words }))
  }

  public func updated(_ latest: [Song]) -> SongIndex {
    var known: [String: SearchableSong] = [:]
    for entry in songs { known[entry.song.id] = entry }
    return SongIndex.from(
      latest.map { song in
        if let before = known[song.id], before.song == song { return before }
        return SearchableSong(song)
      })
  }

  public func find(_ query: String) -> [SongMatch] {
    let words = searchWords(query)
    if words.isEmpty { return songs.map { SongMatch(song: $0.song) } }
    let starts = words.map(startingWith)
    let found = ranked(isSimilar: false) { $0.hasOneOfEach(starts) ? $0.placeOf(words) : nil }
    if !found.isEmpty { return found }
    let options = words.map(similarTo)
    return ranked(isSimilar: true) { $0.placeOfSimilar(options) }
  }

  private func startingWith(_ word: String) -> Set<String> {
    vocabulary.filter { $0.starts(withLiteral: word) }
  }

  private func similarTo(_ word: String) -> Set<String> {
    vocabulary.filter {
      $0.starts(withLiteral: word) || (word.length >= SongIndex.minSimilarLength && areSimilarWords(word, $0))
    }
  }

  private func ranked(isSimilar: Bool, _ placeOf: (SearchableSong) -> SongPlace?) -> [SongMatch] {
    var byRank: [Int: [SongMatch]] = [:]
    for entry in songs {
      guard let place = placeOf(entry) else { continue }
      byRank[place.rank, default: []].append(
        SongMatch(song: entry.song, lineIndex: place.lineIndex, isSimilar: isSimilar))
    }
    return byRank.keys.sorted().flatMap { byRank[$0] ?? [] }
  }
}
