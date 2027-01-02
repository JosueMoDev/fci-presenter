import Foundation

private let maxRelated = 5
private let maxShownWords = 8

public struct RelatedSong: Hashable {
  public let song: Song
  public let labels: [String]
  public let phrase: String?

  public init(song: Song, labels: [String], phrase: String? = nil) {
    self.song = song
    self.labels = labels
    self.phrase = phrase
  }
}

public func rankRelated(_ open: ComparableSong, _ overlaps: [SongOverlap], songCount: Int) -> [RelatedSong] {
  var counts: [String: Int] = [:]
  for label in overlaps.flatMap({ $0.labels }) { counts[label, default: 0] += 1 }
  let phrases = overlaps.compactMap { $0.phrase }
  let rarity = { (count: Int) in log(1 + Double(songCount) / Double(count + 1)) }
  let ranked = overlaps.map { overlap -> (overlap: SongOverlap, title: String, score: Double) in
    var weights = overlap.labels.map { rarity(counts[$0] ?? 0) }
    if let phrase = overlap.phrase {
      weights.append(rarity(phrases.filter { touch(phrase, $0) }.count))
    }
    return (overlap, searchWords(overlap.song.title).joined(separator: " "), weights.reduce(0, +))
  }
  .enumerated()
  .sorted { one, other in
    if one.element.score != other.element.score { return one.element.score > other.element.score }
    let byTitle = one.element.title.compareCodeUnits(other.element.title)
    return byTitle != 0 ? byTitle < 0 : one.offset < other.offset
  }
  return ranked.prefix(maxRelated).map { entry in
    RelatedSong(
      song: entry.element.overlap.song,
      labels: namesOf(open, entry.element.overlap.labels),
      phrase: textOf(open.song, entry.element.overlap.phrase))
  }
}

private func touch(_ one: PhraseSpan, _ other: PhraseSpan) -> Bool {
  one.start < other.start + other.length && other.start < one.start + one.length
}

private func namesOf(_ open: ComparableSong, _ labels: [String]) -> [String] {
  var keys: Set<String> = []
  var names: [String] = []
  for label in labels {
    guard let name = open.labels[label] else { continue }
    if keys.insert(searchWords(name).joined(separator: " ")).inserted { names.append(name) }
  }
  return names
}

private func textOf(_ song: Song, _ phrase: PhraseSpan?) -> String? {
  guard let phrase = phrase else { return nil }
  let words = writtenWords(song.lyrics).dropFirst(phrase.start).prefix(min(phrase.length, maxShownWords))
    .joined(separator: " ")
  return phrase.length > maxShownWords ? "\(words)…" : words
}
