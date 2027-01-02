import Core
import Foundation

final class FakeBible: BibleProvider, SettingsStore {
  static let version = BibleVersion(
    id: "7", abbreviation: "ABC", title: "Versión de prueba", publisher: "Editorial", copyright: "© Editorial")
  static let other = BibleVersion(id: "8", abbreviation: "XYZ", title: "Otra versión")
  static let genesis = BibleBook(id: "GEN", name: "Génesis", testament: .old, chapterCount: 50)
  static let mark = BibleBook(id: "MRK", name: "Marcos", testament: .newer, chapterCount: 16)
  static let john = BibleBook(id: "JHN", name: "Juan", testament: .newer, chapterCount: 21)
  static let ready = AppSettings(defaultVersionId: "7")

  let available: [BibleVersion]
  var settings: AppSettings
  var failure: BibleFailure?
  var failsToSaveSettings = false
  var damaged: Set<String> = []
  var omittedVerses: [String: Set<Int>] = [:]
  var versionsWithoutGroups: Set<String> = []

  init(settings: AppSettings = AppSettings(), available: [BibleVersion] = [FakeBible.version, FakeBible.other]) {
    self.settings = settings
    self.available = available
  }

  static func chapterOf(_ version: BibleVersion, _ book: BibleBook, _ number: Int) -> BibleChapter {
    BibleChapter(
      version: version, book: book, number: number,
      blocks: [
        ChapterBlock(heading: "Un título"),
        ChapterBlock(
          verses: [(1, "1"), (2, "2-3"), (4, "4")].map { verse, label in
            VerseText(verse: verse, label: label, text: "\(book.name) \(number), texto \(label).")
          }),
      ])
  }

  func versions() -> Deferred<Result<[BibleVersion], BibleFailure>> { answer { self.available } }

  func books(_ version: BibleVersion) -> Deferred<Result<[BibleBook], BibleFailure>> {
    if damaged.contains(version.id) { return .value(.failure(.unavailable)) }
    return answer { [FakeBible.genesis, FakeBible.mark, FakeBible.john] }
  }

  func chapter(_ version: BibleVersion, _ book: BibleBook, _ number: Int) -> Deferred<Result<BibleChapter, BibleFailure>> {
    answer {
      let chapter = FakeBible.chapterOf(version, book, number)
      let omitted = self.omittedVerses[version.id] ?? []
      let apart = self.versionsWithoutGroups.contains(version.id)
      let blocks = chapter.blocks.map { block in
        ChapterBlock(
          heading: block.heading,
          verses: block.verses.filter { !omitted.contains($0.verse) }.flatMap { part -> [VerseText] in
            guard apart else { return [part] }
            return (part.verse...part.lastVerse).map { VerseText(verse: $0, label: "\($0)", text: "\(book.name) \(number), texto \($0).") }
          })
      }
      return BibleChapter(version: version, book: book, number: number, blocks: blocks)
    }
  }

  func search(_ version: BibleVersion, _ query: String) -> Deferred<Result<BibleMatches, BibleFailure>> {
    answer {
      let found = [3, 4].flatMap { chapter in
        FakeBible.chapterOf(version, FakeBible.john, chapter).verses.filter { matchesWords($0.text, searchWords(query)) }
          .map { VerseMatch(book: FakeBible.john, chapter: chapter, verse: $0) }
      }
      return BibleMatches(shown: found, total: found.count)
    }
  }

  func load() -> Deferred<AppSettings> { .value(settings) }

  func save(_ settings: AppSettings) -> Deferred<Void> {
    if failsToSaveSettings { return .failure(StorageDown()) }
    self.settings = settings
    return .value(())
  }

  private func answer<Value>(_ value: @escaping () -> Value) -> Deferred<Result<Value, BibleFailure>> {
    if let failure = failure { return .value(.failure(failure)) }
    return .value(.success(value()))
  }
}
