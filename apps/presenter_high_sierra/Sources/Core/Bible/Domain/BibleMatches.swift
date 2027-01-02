public struct VerseMatch: Hashable {
  public let book: BibleBook
  public let chapter: Int
  public let verse: VerseText

  public init(book: BibleBook, chapter: Int, verse: VerseText) {
    self.book = book
    self.chapter = chapter
    self.verse = verse
  }

  public var citation: String { "\(book.name) \(chapter):\(verse.label)" }
}

public struct BibleMatches: Hashable {
  public let shown: [VerseMatch]
  public let total: Int

  public init(shown: [VerseMatch] = [], total: Int = 0) {
    self.shown = shown
    self.total = total
  }
}
