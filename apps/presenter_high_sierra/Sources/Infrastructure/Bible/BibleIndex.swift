import Core

public struct IndexedVerse {
  public let bookId: String
  public let chapter: Int
  public let verse: VerseText
  public let words: String
}

public func bibleIndexOf(_ text: BibleText) -> [IndexedVerse] {
  spanishBookOrder.flatMap { bookId -> [IndexedVerse] in
    guard let book = text[bookId] else { return [] }
    return book.order.flatMap { chapter in
      versesOf(book.chapters[chapter] ?? []).map { verse in
        IndexedVerse(bookId: bookId, chapter: chapter, verse: verse, words: searchable(searchWords(verse.text)))
      }
    }
  }
}

public func findVerses(_ index: [IndexedVerse], _ query: String) -> [IndexedVerse] {
  let words = searchWords(query)
  if words.isEmpty { return [] }
  let phrase = searchable(words)
  let starts = words.map { " \($0)" }
  var phrases: [IndexedVerse] = []
  var others: [IndexedVerse] = []
  for verse in index {
    if verse.words.contains(literal: phrase) {
      phrases.append(verse)
    } else if starts.allSatisfy({ verse.words.contains(literal: $0) }) {
      others.append(verse)
    }
  }
  return phrases + others
}

private func searchable(_ words: [String]) -> String { " \(words.joined(separator: " "))" }
