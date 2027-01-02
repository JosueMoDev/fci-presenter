import Core
import Foundation

public struct VerseSelection: Hashable {
  public let first: Int
  public let last: Int

  public init(first: Int, last: Int) {
    self.first = first
    self.last = last
  }
}

public struct BibleState: Equatable {
  public var versions: [BibleVersion] = []
  public var version: BibleVersion?
  public var books: [BibleBook] = []
  public var chapter: BibleChapter?
  public var selection: VerseSelection?
  public var passage: VerseId?
  public var openings = 0
  public var isLoading = false
  public var failure: BibleFailure?

  public init(isLoading: Bool = false) {
    self.isLoading = isLoading
  }

  func loading() -> BibleState { copy(isLoading: true, failure: nil) }

  func failed(_ failure: BibleFailure) -> BibleState { copy(isLoading: false, failure: failure) }

  func loaded(_ versions: [BibleVersion]) -> BibleState {
    var next = copy(isLoading: false, failure: nil)
    next.versions = versions
    return next
  }

  func withVersion(_ version: BibleVersion, _ books: [BibleBook]) -> BibleState {
    var next = copy(isLoading: false, failure: nil)
    next.version = version
    next.books = books
    return next
  }

  func withChapter(_ chapter: BibleChapter, _ selection: VerseSelection?, passage: VerseId? = nil) -> BibleState {
    let isSameReading = selection == nil && self.chapter?.book.id == chapter.book.id && self.chapter?.number == chapter.number
    return showing(chapter, selection, isSameReading ? openings : openings + 1, passage: passage)
  }

  func reopened() -> BibleState { showing(chapter, nil, openings + 1) }

  func withSelected(_ selection: VerseSelection) -> BibleState { showing(chapter, selection, openings) }

  private func showing(_ chapter: BibleChapter?, _ selection: VerseSelection?, _ openings: Int, passage: VerseId? = nil)
    -> BibleState
  {
    var next = copy(isLoading: false, failure: nil)
    next.chapter = chapter
    next.selection = selection
    next.passage = passage
    next.openings = openings
    return next
  }

  private func copy(isLoading: Bool, failure: BibleFailure?) -> BibleState {
    var next = self
    next.isLoading = isLoading
    next.failure = failure
    return next
  }
}

public func bibleFailureText(_ failure: BibleFailure) -> String {
  switch failure {
  case .versionNotFound: return "Esta versión no está disponible. Elige una en la lista de versiones."
  case .unavailable: return "No se pudo leer la Biblia. Intenta de nuevo."
  }
}

private let minLetters = 3

public func bibleWordsOf(_ query: String, _ books: [BibleBook]) -> String? {
  if searchWords(query).joined().count < minLetters { return nil }
  let hasDigit = query.rangeOfCharacter(from: .decimalDigits) != nil
  let isReference = hasDigit && BibleReference.parse(query, books) != nil
  return isReference ? nil : query
}

public func bibleMatchesLabel(_ matches: BibleMatches) -> String {
  if matches.total == 0 { return "Sin resultados" }
  if matches.total > matches.shown.count { return "Primeros \(matches.shown.count) de \(matches.total) versículos" }
  if matches.total == 1 { return "1 versículo" }
  return "\(matches.total) versículos"
}

public func loadPassage(_ source: BibleProvider, _ id: VerseId) -> Deferred<Result<ProjectableContent, BibleFailure>> {
  source.versions().then { versions -> Deferred<Result<ProjectableContent, BibleFailure>> in
    switch versions {
    case .failure(let reason): return .value(.failure(reason))
    case .success(let all):
      guard let version = all.first(where: { $0.id == id.versionId }) else { return .value(.failure(.versionNotFound)) }
      return source.books(version).then { books -> Deferred<Result<ProjectableContent, BibleFailure>> in
        switch books {
        case .failure(let reason): return .value(.failure(reason))
        case .success(let allBooks):
          guard let book = allBooks.first(where: { $0.id == id.bookId }) else { return .value(.failure(.unavailable)) }
          return source.chapter(version, book, id.chapter).map { chapter in
            switch chapter {
            case .failure(let reason): return .failure(reason)
            case .success(let found):
              let content = found.passageContent(id)
              return content.fragments.isEmpty ? .failure(.unavailable) : .success(content)
            }
          }
        }
      }
    }
  }.recover { _ in .failure(.unavailable) }
}

extension BibleChapter {
  public func hasSeveral(_ passage: VerseId) -> Bool {
    verses.filter { passage.touches($0.verse, $0.lastVerse) }.count > 1
  }

  public func liveRangeIn(_ live: ProjectableContent?) -> VerseId? {
    guard let live = live, isSameReadingAs(live.origin) else { return nil }
    let parts = live.fragments.compactMap(BibleChapter.verseOf).map { number in
      verseWith(number) ?? VerseText(verse: number, label: "\(number)", text: "")
    }
    guard parts.count >= 2 else { return nil }
    let range = VerseId.ofVerses(
      versionId: version.id, bookId: book.id, chapter: number,
      verses: parts.flatMap { part in Array(part.verse...part.lastVerse) })
    guard let found = range else { return nil }
    let isWhole = verses.allSatisfy { found.touches($0.verse, $0.lastVerse) }
    return isWhole ? nil : found
  }
}

public final class VerseClicks {
  public static let wait: TimeInterval = 0.25

  private let onClick: (Int) -> Void
  private let onDoubleClick: (Int) -> Void
  private let timer = Later()
  private var pending: Int?
  private var settled: Int?

  public init(onClick: @escaping (Int) -> Void, onDoubleClick: @escaping (Int) -> Void) {
    self.onClick = onClick
    self.onDoubleClick = onDoubleClick
  }

  public func click(_ verse: Int) {
    let isWaiting = timer.isWaiting
    if isWaiting && settled == verse { return }
    let isSecond = isWaiting && pending == verse
    cancel()
    if isSecond {
      settled = verse
      timer.run(after: VerseClicks.wait) { [weak self] in self?.cancel() }
      onDoubleClick(verse)
      return
    }
    pending = verse
    timer.run(after: VerseClicks.wait) { [weak self] in
      self?.cancel()
      self?.onClick(verse)
    }
  }

  public func cancel() {
    timer.cancel()
    pending = nil
    settled = nil
  }
}
