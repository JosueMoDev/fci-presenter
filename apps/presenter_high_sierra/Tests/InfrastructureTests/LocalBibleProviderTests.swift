import Core
import Foundation
import Infrastructure
import XCTest

private final class MemoryBibleFiles: BibleFiles {
  private let lock = NSLock()
  private var readCount = 0
  var contents: [String: JSON] = [:]

  var reads: Int {
    lock.lock()
    defer { lock.unlock() }
    return readCount
  }

  func names() throws -> Set<String> { Set(contents.keys) }

  func read(_ name: String) throws -> Data {
    lock.lock()
    readCount += 1
    lock.unlock()
    return (contents[name] ?? .null).data
  }
}

private func item(_ verses: [Int], _ lines: [String], type: String = "verse", startsParagraph: Bool = false) -> JSON {
  ["type": .string(type), "verse_numbers": .array(verses.map { .int($0) }), "lines": .array(lines.map { .string($0) }), "np": .bool(startsParagraph)]
}

private let appBibles = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
  .deletingLastPathComponent().appendingPathComponent("presenter/assets/bibles")

final class LocalBibleProviderTests: XCTestCase {
  private var files = MemoryBibleFiles()
  private var provider: LocalBibleProvider!

  override func setUp() {
    files = MemoryBibleFiles()
    provider = LocalBibleProvider(files)
  }

  private func value<Value>(_ deferred: Deferred<Result<Value, BibleFailure>>) throws -> Value { try awaited(deferred).get() }

  private func onlyVersion() throws -> BibleVersion { try XCTUnwrap(try value(provider.versions()).first) }

  func testOffersOnlyTheVersionsWhoseFileIsPresent() throws {
    files.contents = ["rv1909.json": .null, "other.json": .null]

    XCTAssertEqual(try value(provider.versions()).map { $0.id }, ["RVR1909"])
  }

  func testReadsParagraphsHeadingsJoinedAndSplitVerses() throws {
    files.contents["ntv.json"] = [
      "books": [
        [
          "usfm": "JHN",
          "chapters": [
            [
              "usfm": "JHN.1",
              "items": [
                item([], ["Un título"], type: "heading1"), item([1], ["Uno,", "sigue"], startsParagraph: true),
                item([2, 3], ["Dos<note caller=\"+\"></note>."]), item([4], ["Cuatro"], startsParagraph: true),
                item([], ["Selah"], type: "label"), item([4], ["termina"]),
              ],
            ]
          ],
        ]
      ]
    ]
    let version = try onlyVersion()
    let books = try value(provider.books(version))
    XCTAssertEqual(books.count, 1)
    let book = try XCTUnwrap(books.first)

    let chapter = try value(provider.chapter(version, book, 1))

    XCTAssertEqual(book.name, "Juan")
    XCTAssertEqual(book.testament, .newer)
    XCTAssertEqual(chapter.blocks.map { $0.heading }, ["Un título", "", "", "Selah", ""])
    XCTAssertEqual(
      chapter.verses,
      [
        VerseText(verse: 1, label: "1", text: "Uno, sigue"), VerseText(verse: 2, label: "2-3", text: "Dos."),
        VerseText(verse: 4, label: "4", text: "Cuatro termina"),
      ])
    XCTAssertEqual(files.reads, 1)
  }

  func testFindsVersesByWordsWithTheExactPhraseFirst() throws {
    files.contents["rv1909.json"] = [
      "books": [
        [
          "id": "JHN",
          "chapters": [
            [
              "number": 3,
              "verses": [
                ["number": 1, "text": "Amó Dios de tal modo y manera"], ["number": 2, "text": "Porque de tal manera amó Dios al mundo"],
                ["number": 3, "text": "El mundo"],
              ],
            ]
          ],
        ]
      ]
    ]
    let version = try onlyVersion()
    let found = { (query: String) in try self.value(self.provider.search(version, query)).shown.map { $0.citation } }

    XCTAssertEqual(try found("de tal manera amo"), ["Juan 3:2", "Juan 3:1"])
    XCTAssertEqual(try found("MUND"), ["Juan 3:2", "Juan 3:3"])
    XCTAssertEqual(try found("undo"), [])
    XCTAssertEqual(try found(" ,"), [])
  }

  func testCA02AVersionIsReadOnceEvenWhenAskedAtTheSameTime() throws {
    files.contents["rv1909.json"] = [
      "books": [["usfm": "JHN", "chapters": [["usfm": "JHN.1", "items": [item([1], ["En el principio"])]]]]]
    ]
    let version = try onlyVersion()

    let loaded = try awaited(Deferred.all([provider.books(version), provider.books(version)]))
    let book = try XCTUnwrap(try loaded.first?.get().first)
    _ = try awaited(provider.chapter(version, book, 1))
    _ = try awaited(provider.search(version, "principio"))

    XCTAssertEqual(files.reads, 1)
  }

  func testADamagedFileIsExplainedAndCanBeReadAgain() throws {
    files.contents["ntv.json"] = ["books": []]
    let version = try onlyVersion()
    for attempt in 1...2 {
      XCTAssertEqual(try awaited(provider.books(version)).map { $0.count }, .failure(.unavailable))
      XCTAssertEqual(files.reads, attempt)
    }
  }

  func testCA02EveryBibleInTheAppHasAllBooksAndChapters() throws {
    let folder = LocalBibleProvider(FolderBibleFiles(appBibles))
    let versions = try value(folder.versions())
    XCTAssertTrue(versions.map { $0.id }.contains("RVR1909"))
    let firstVersion = try XCTUnwrap(versions.first)
    let firstBooks = try value(folder.books(firstVersion))
    let chapterCounts = Dictionary(uniqueKeysWithValues: firstBooks.map { ($0.id, $0.chapterCount) })
    XCTAssertEqual(firstBooks.map { $0.id }, spanishBookOrder)
    XCTAssertEqual(chapterCounts.values.reduce(0, +), 1189)
    var missing: [String] = []
    var countsByVersion: [String: [String: Int]] = [:]
    for version in versions {
      let books = Dictionary(uniqueKeysWithValues: try value(folder.books(version)).map { ($0.id, $0) })
      countsByVersion[version.id] = books.mapValues { $0.chapterCount }
      for (id, count) in chapterCounts {
        for number in 1...count {
          let chapter = try books[id].map { try awaited(folder.chapter(version, $0, number)) }
          let isReadable: Bool
          if case .success(let value)? = chapter {
            isReadable = !value.verses.isEmpty && value.verses.allSatisfy { !$0.text.isEmpty }
          } else {
            isReadable = false
          }
          if !isReadable { missing.append("\(version.id) \(id) \(number)") }
        }
      }
    }
    XCTAssertEqual(missing, [])
    XCTAssertEqual(countsByVersion, Dictionary(uniqueKeysWithValues: versions.map { ($0.id, chapterCounts) }))
  }
}
