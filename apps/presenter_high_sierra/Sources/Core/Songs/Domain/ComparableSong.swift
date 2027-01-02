public final class ComparableSong {
  private static let minPhraseWords = 4

  public let song: Song
  public let labels: [String: String]
  public let labelOrder: [String]
  private let words: [String]
  private lazy var positions: [String: [Int]] = findPositions()

  public init(_ song: Song) {
    self.song = song
    var labels: [String: String] = [:]
    var order: [String] = []
    for (kind, names) in [("artist", song.artists), ("genre", song.genres), ("topic", song.topics)] {
      for name in names {
        let words = searchWords(name)
        guard !words.isEmpty else { continue }
        let key = "\(kind):\(words.joined(separator: " "))"
        if labels[key] == nil { order.append(key) }
        labels[key] = name
      }
    }
    self.labels = labels
    labelOrder = order
    words = searchWords(song.lyrics)
  }

  public func overlapWith(_ other: ComparableSong) -> SongOverlap? {
    if other.song.id == song.id { return nil }
    let shared = labelOrder.filter { other.labels[$0] != nil }
    let phrase = longestPhraseIn(other.words)
    if shared.isEmpty && phrase == nil { return nil }
    return SongOverlap(song: other.song, labels: shared, phrase: phrase)
  }

  private func findPositions() -> [String: [Int]] {
    var positions: [String: [Int]] = [:]
    for (index, word) in words.enumerated() {
      positions[word, default: []].append(index)
    }
    return positions
  }

  private func longestPhraseIn(_ others: [String]) -> PhraseSpan? {
    var longest: PhraseSpan?
    for index in others.indices {
      for start in positions[others[index]] ?? [] {
        let length = sharedLength(start, others, index)
        if length >= ComparableSong.minPhraseWords && length > (longest?.length ?? 0) {
          longest = PhraseSpan(start: start, length: length)
        }
      }
    }
    return longest
  }

  private func sharedLength(_ start: Int, _ others: [String], _ index: Int) -> Int {
    let isInsideOne = start > 0 && index > 0 && words[start - 1] == others[index - 1]
    if isInsideOne { return 0 }
    var length = 0
    while start + length < words.count && index + length < others.count
      && words[start + length] == others[index + length]
    {
      length += 1
    }
    return length
  }
}
