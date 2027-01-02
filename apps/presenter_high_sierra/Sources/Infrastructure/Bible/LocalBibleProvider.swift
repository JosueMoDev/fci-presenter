import Core
import Foundation

private struct LocalBible {
  let text: BibleText
  let index: [IndexedVerse]
}

public final class LocalBibleProvider: BibleProvider {
  private static let shownMatches = 100

  private let files: BibleFiles
  private let queue = DispatchQueue(label: "org.fraternidadcristiana.presenter.bible", qos: .userInitiated)
  private var bibles: [String: Deferred<LocalBible>] = [:]

  public init(_ files: BibleFiles) {
    self.files = files
  }

  public func versions() -> Deferred<Result<[BibleVersion], BibleFailure>> {
    guarded(Deferred.on(queue) { [files] in
      let names = try files.names()
      return localBibles.filter { names.contains($0.file) }.map { $0.version }
    })
  }

  public func books(_ version: BibleVersion) -> Deferred<Result<[BibleBook], BibleFailure>> {
    guarded(bibleOf(version).map { LocalBibleProvider.booksIn($0.text) })
  }

  public func chapter(_ version: BibleVersion, _ book: BibleBook, _ number: Int)
    -> Deferred<Result<BibleChapter, BibleFailure>>
  {
    guarded(
      bibleOf(version).map { bible in
        guard let blocks = bible.text[book.id]?.chapters[number] else { throw FormatError("Missing chapter") }
        return BibleChapter(version: version, book: book, number: number, blocks: blocks)
      })
  }

  public func search(_ version: BibleVersion, _ query: String) -> Deferred<Result<BibleMatches, BibleFailure>> {
    guarded(
      bibleOf(version).then { [queue] bible in
        Deferred.on(queue) {
          var books: [String: BibleBook] = [:]
          for book in LocalBibleProvider.booksIn(bible.text) { books[book.id] = book }
          let found = findVerses(bible.index, query)
          return BibleMatches(
            shown: found.prefix(LocalBibleProvider.shownMatches).compactMap { match in
              books[match.bookId].map { VerseMatch(book: $0, chapter: match.chapter, verse: match.verse) }
            },
            total: found.count)
        }
      })
  }

  private static func booksIn(_ text: BibleText) -> [BibleBook] {
    let firstOfNewTestament = spanishBookOrder.firstIndex(of: "MAT") ?? 0
    return spanishBookOrder.enumerated().compactMap { index, id in
      guard let chapters = text[id]?.chapters, let last = chapters.keys.max() else { return nil }
      return BibleBook(
        id: id, name: spanishBookNames[id] ?? id, testament: index < firstOfNewTestament ? .old : .newer,
        chapterCount: last)
    }
  }

  private func bibleOf(_ version: BibleVersion) -> Deferred<LocalBible> {
    if let loading = bibles[version.id] { return loading }
    let loading = load(version)
    bibles[version.id] = loading
    loading.whenDone { [weak self] outcome in
      if case .failure = outcome { self?.bibles[version.id] = nil }
    }
    return loading
  }

  private func load(_ version: BibleVersion) -> Deferred<LocalBible> {
    Deferred.on(queue) { [files] in
      guard let name = localBibles.first(where: { $0.version.id == version.id })?.file else {
        throw FormatError("Unknown version")
      }
      let text = try bibleTextFrom(try files.read(name))
      return LocalBible(text: text, index: bibleIndexOf(text))
    }
  }

  private func guarded<Value>(_ request: Deferred<Value>) -> Deferred<Result<Value, BibleFailure>> {
    request.map { .success($0) }.recover { _ in .failure(.unavailable) }
  }
}
