private let maxBookWords = 4
private let citationNumbers = TextPattern(
  #"(?<![\d:.])(\d{1,3})\s?[:.]\s?(\d{1,3})(?:\s?[-–—]\s?(\d{1,3}))?(?![\d:])"#)
private let citationEnding = TextPattern("[,;.!?()¿¡\"«»]")

public struct WrittenCitation: Hashable {
  public let book: BibleBook
  public let chapter: Int
  public let firstVerse: Int
  public let lastVerse: Int
}

public func citationsIn(_ text: String, _ books: [BibleBook]) -> [WrittenCitation] {
  var names: [String: BibleBook] = [:]
  for book in books {
    for alias in spanishBookAliases[book.id] ?? [] { names[alias] = book }
    names[searchWords(book.name).joined()] = book
  }
  var found: [WrittenCitation] = []
  var seen: Set<WrittenCitation> = []
  for match in citationNumbers.matches(in: text) {
    guard let chapter = Int(match[1] ?? ""), let first = Int(match[2] ?? "") else { continue }
    let last = Int(match[3] ?? "\(first)") ?? first
    let before = citationEnding.split(text.substring(0, match.start)).last ?? ""
    guard let book = bookIn(searchWords(before), names), chapter >= 1, first >= 1, last >= first,
      chapter <= book.chapterCount
    else { continue }
    let citation = WrittenCitation(book: book, chapter: chapter, firstVerse: first, lastVerse: last)
    if seen.insert(citation).inserted { found.append(citation) }
  }
  return found
}

private func bookIn(_ words: [String], _ names: [String: BibleBook]) -> BibleBook? {
  var count = maxBookWords
  while count > 0 {
    if count <= words.count, let book = names[words.suffix(count).joined()] { return book }
    count -= 1
  }
  return nil
}
