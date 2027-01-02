public struct BibleChapter: Hashable {
  public static let module = "bible"
  private static let fragmentPrefix = "verse-"

  public let version: BibleVersion
  public let book: BibleBook
  public let number: Int
  public let blocks: [ChapterBlock]

  public init(version: BibleVersion, book: BibleBook, number: Int, blocks: [ChapterBlock]) {
    self.version = version
    self.book = book
    self.number = number
    self.blocks = blocks
  }

  public static func fragmentId(_ verse: Int) -> String { "\(fragmentPrefix)\(verse)" }

  public static func verseOf(_ fragment: Fragment) -> Int? {
    guard fragment.id.starts(withLiteral: fragmentPrefix) else { return nil }
    return Int(fragment.id.substring(fragmentPrefix.length))
  }

  public var title: String { "\(book.name) \(number)" }

  private var reading: String { "\(book.id).\(number)" }

  public func isSameReadingAs(_ origin: ContentOrigin) -> Bool {
    origin.module == BibleChapter.module && origin.id.components(separatedBy: "/").last == reading
  }

  public func verseWith(_ number: Int) -> VerseText? { verses.first { $0.covers(number) } }

  public func citation(_ label: String) -> String { "\(title):\(label) · \(version.abbreviation)" }

  public var verses: [VerseText] { versesOf(blocks) }

  public func toProjectable() -> ProjectableContent {
    ProjectableContent(
      origin: ContentOrigin(module: BibleChapter.module, id: "\(version.id)/\(reading)"),
      title: "\(title) · \(version.abbreviation)",
      fragments: verses.map(fragmentOf))
  }

  public func serviceReference(_ verse: Int) -> ProjectableContent? { passageReference(verse, verse) }

  public func passageReference(_ from: Int, _ to: Int) -> ProjectableContent? {
    guard let first = verseWith(min(from, to)), let last = verseWith(max(from, to)),
      first.verse <= last.lastVerse
    else { return nil }
    return referenceTo(Array(first.verse...last.lastVerse))
  }

  public func referenceTo<Verses: Sequence>(_ chosen: Verses) -> ProjectableContent? where Verses.Element == Int {
    guard
      let id = VerseId.ofVerses(versionId: version.id, bookId: book.id, chapter: number, verses: chosen)
    else { return nil }
    return ProjectableContent(
      origin: ContentOrigin(module: BibleChapter.module, id: id.description),
      title: citation(id.label),
      fragments: [])
  }

  public func passageContent(_ id: VerseId) -> ProjectableContent {
    toProjectable().with(
      fragments: verses.filter { id.touches($0.verse, $0.lastVerse) }.map(fragmentOf))
  }

  private func fragmentOf(_ verse: VerseText) -> Fragment {
    Fragment(id: BibleChapter.fragmentId(verse.verse), text: verse.text, citation: citation(verse.label))
  }
}
