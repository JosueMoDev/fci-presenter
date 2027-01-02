private let referencePattern = TextPattern(#"^([123]?)([a-z]+)(\d+)?(?: (\d+))?$"#)
private let letterGap = TextPattern("(?<=[a-z]) (?=[a-z])")
private let numberGap = TextPattern(#"^([123]) (?=[a-z])|(?<=[a-z]) (?=\d)"#)

public struct BibleReference: Hashable {
  public let book: BibleBook
  public let chapter: Int
  public let verse: Int?

  public init(book: BibleBook, chapter: Int, verse: Int? = nil) {
    self.book = book
    self.chapter = chapter
    self.verse = verse
  }

  public static func parse(_ text: String, _ books: [BibleBook]) -> BibleReference? {
    let joined = searchWords(text).joined(separator: " ")
    let compact = numberGap.replacingAll(in: letterGap.replacingAll(in: joined, with: "")) { $0[1] ?? "" }
    guard let match = referencePattern.firstMatch(in: compact),
      let book = findBook("\(match[1] ?? "")\(match[2] ?? "")", books)
    else { return nil }
    let first = match[3].flatMap { Int($0) }
    let second = match[4].flatMap { Int($0) }
    let isVerseOfOnlyChapter = book.chapterCount == 1 && first != nil && second == nil && (first ?? 0) > 1
    let reference =
      isVerseOfOnlyChapter
      ? BibleReference(book: book, chapter: 1, verse: first)
      : BibleReference(book: book, chapter: first ?? 1, verse: second)
    let isPossible = reference.chapter >= 1 && reference.chapter <= book.chapterCount
    return isPossible ? reference : nil
  }

  private static func findBook(_ text: String, _ books: [BibleBook]) -> BibleBook? {
    let names = books.map { searchWords($0.name).joined() }
    let indexed = Array(zip(books, names))
    return indexed.first { $0.1 == text }?.0
      ?? books.first { spanishBookAliases[$0.id]?.contains(text) ?? false }
      ?? indexed.first { $0.1.starts(withLiteral: text) }?.0
  }
}
