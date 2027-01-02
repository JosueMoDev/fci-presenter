private let verseIdPattern = TextPattern(#"^([^/]+)/([A-Z0-9]{3})\.(\d+)\.(\d+(?:-\d+)?(?:,\d+(?:-\d+)?)*)$"#)

public struct VerseId: Hashable, CustomStringConvertible {
  public let versionId: String
  public let bookId: String
  public let chapter: Int
  public let verse: Int
  public let lastVerse: Int
  public let skipped: Set<Int>

  public init(versionId: String, bookId: String, chapter: Int, verse: Int, lastVerse: Int, skipped: Set<Int> = []) {
    self.versionId = versionId
    self.bookId = bookId
    self.chapter = chapter
    self.verse = verse
    self.lastVerse = lastVerse
    self.skipped = skipped
  }

  public static func ofVerses<Verses: Sequence>(
    versionId: String, bookId: String, chapter: Int, verses: Verses
  ) -> VerseId? where Verses.Element == Int {
    let chosen = Set(verses)
    guard let first = chosen.min(), let last = chosen.max() else { return nil }
    return VerseId(
      versionId: versionId, bookId: bookId, chapter: chapter, verse: first, lastVerse: last,
      skipped: Set((first..<last).filter { !chosen.contains($0) }))
  }

  public static func tryParse(_ text: String) -> VerseId? {
    guard let match = verseIdPattern.firstMatch(in: text), let chapter = Int(match[3] ?? "") else {
      return nil
    }
    let verses = (match[4] ?? "").components(separatedBy: ",").flatMap(numbersIn)
    return ofVerses(versionId: match[1] ?? "", bookId: match[2] ?? "", chapter: chapter, verses: verses)
  }

  private static func numbersIn(_ range: String) -> [Int] {
    let ends = range.components(separatedBy: "-").compactMap { Int($0) }
    guard let first = ends.first, let last = ends.last, first <= last else { return [] }
    return Array(first...last)
  }

  public var verses: [Int] {
    guard verse <= lastVerse else { return [] }
    return (verse...lastVerse).filter { !skipped.contains($0) }
  }

  public var label: String {
    var ranges: [(Int, Int)] = []
    for verse in verses {
      if let last = ranges.last, last.1 == verse - 1 {
        ranges[ranges.count - 1] = (last.0, verse)
      } else {
        ranges.append((verse, verse))
      }
    }
    return ranges.map { $0.0 == $0.1 ? "\($0.0)" : "\($0.0)-\($0.1)" }.joined(separator: ",")
  }

  public func covers(_ verse: Int) -> Bool {
    verse >= self.verse && verse <= lastVerse && !skipped.contains(verse)
  }

  public func touches(_ first: Int, _ last: Int) -> Bool {
    verses.contains { $0 >= first && $0 <= last }
  }

  public func joinedWith(_ other: VerseId) -> VerseId? {
    let isSameChapter = versionId == other.versionId && bookId == other.bookId && chapter == other.chapter
    let isTouching = verse <= other.lastVerse + 1 && other.verse <= lastVerse + 1
    guard isSameChapter && isTouching else { return nil }
    return VerseId.ofVerses(
      versionId: versionId, bookId: bookId, chapter: chapter, verses: verses + other.verses)
  }

  public var description: String { "\(versionId)/\(bookId).\(chapter).\(label)" }
}
