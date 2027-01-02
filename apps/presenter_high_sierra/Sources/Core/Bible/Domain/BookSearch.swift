private let numberAfterLetter = TextPattern(#"(?<=\p{L})(?=\d)"#)
private let numberPattern = TextPattern(#"^\d+$"#)

public struct BookSearch: Hashable {
  private static let worstRank = 4

  public let books: [BibleBook]
  public let numbers: [String]

  public init(books: [BibleBook], numbers: [String] = []) {
    self.books = books
    self.numbers = numbers
  }

  public static func of(_ text: String, _ books: [BibleBook]) -> BookSearch {
    var words = searchWords(numberAfterLetter.replacingAll(in: text, with: " "))
    var numbers: [String] = []
    while words.count > 1, let last = words.last, numberPattern.hasMatch(last) {
      numbers.insert(words.removeLast(), at: 0)
    }
    if words.isEmpty { return BookSearch(books: books) }
    let ranks = books.map { rankOf($0, words) }
    return BookSearch(
      books: (0..<worstRank).flatMap { rank in zip(books, ranks).filter { $0.1 == rank }.map { $0.0 } },
      numbers: numbers)
  }

  private static func rankOf(_ book: BibleBook, _ words: [String]) -> Int {
    let text = words.joined()
    let name = searchWords(book.name).joined()
    if name == text { return 0 }
    if spanishBookAliases[book.id]?.contains(text) ?? false { return 1 }
    if name.starts(withLiteral: text) { return 2 }
    return matchesWords(book.name, words) ? 3 : worstRank
  }

  public func referenceTo(_ book: BibleBook) -> BibleReference? {
    BibleReference.parse(([book.name] + numbers).joined(separator: " "), [book])
  }
}
