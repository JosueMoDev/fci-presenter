import Core
import XCTest

private let singleChapter: Set<String> = ["OBA", "PHM", "2JN", "3JN", "JUD"]

private func everyBook(testament: Testament, chapters: (String) -> Int) -> [BibleBook] {
  spanishBookOrder.map { id in BibleBook(id: id, name: spanishBookNames[id] ?? id, testament: testament, chapterCount: chapters(id)) }
}

private let books = everyBook(testament: .old) { singleChapter.contains($0) ? 1 : 150 }

private let chapter = BibleChapter(
  version: BibleVersion(id: "1", abbreviation: "ABC", title: "Versión", copyright: "© Editorial"),
  book: BibleBook(id: "JHN", name: "Juan", testament: .newer, chapterCount: 21), number: 3,
  blocks: [
    ChapterBlock(heading: "Título"),
    ChapterBlock(verses: [VerseText(verse: 1, label: "1", text: "Uno"), VerseText(verse: 2, label: "2-3", text: "Dos")]),
    ChapterBlock(verses: [VerseText(verse: 2, label: "2-3", text: "continúa")]),
  ])

private let passageChapter = BibleChapter(
  version: BibleVersion(id: "7", abbreviation: "ABC", title: "Prueba"),
  book: BibleBook(id: "JHN", name: "Juan", testament: .newer, chapterCount: 21), number: 3,
  blocks: [
    ChapterBlock(verses: [
      VerseText(verse: 1, label: "1", text: "Uno"), VerseText(verse: 2, label: "2-3", text: "Dos y tres"),
      VerseText(verse: 4, label: "4", text: "Cuatro"), VerseText(verse: 5, label: "5", text: "Cinco"),
    ])
  ])

private func searchBook(_ id: String, _ name: String, _ chapters: Int) -> BibleBook {
  BibleBook(id: id, name: name, testament: .newer, chapterCount: chapters)
}

private let searchBooks = [
  searchBook("EXO", "Éxodo", 40), searchBook("JHN", "Juan", 21), searchBook("1CO", "1 Corintios", 16),
  searchBook("2CO", "2 Corintios", 13), searchBook("COL", "Colosenses", 4), searchBook("1JN", "1 Juan", 5),
  searchBook("JUD", "Judas", 1),
]

final class BibleReferenceTests: XCTestCase {
  func testThereAre66BooksAndEveryOneIsFoundByItsName() {
    XCTAssertEqual(books.count, 66)
    for book in books { XCTAssertEqual(BibleReference.parse("\(book.name) 1", books)?.book, book, book.name) }
  }

  func testUnderstandsEachWrittenReference() {
    let cases: [(String, String, Int, Int?)] = [
      ("jn 3 16", "JHN", 3, 16), ("Juan 3:16", "JHN", 3, 16), ("san juan 3.16", "JHN", 3, 16), ("jn3:16", "JHN", 3, 16),
      ("1 co 13", "1CO", 13, nil), ("1co13:4", "1CO", 13, 4), ("1 Juan 4:8", "1JN", 4, 8), ("ÉXODO 20", "EXO", 20, nil),
      ("sal 119 105", "PSA", 119, 105), ("salmo 23", "PSA", 23, nil), ("fil 4 13", "PHP", 4, 13), ("judas 24", "JUD", 1, 24),
      ("apoc 21", "REV", 21, nil), ("mateo", "MAT", 1, nil),
    ]
    for (text, book, chapter, verse) in cases {
      let reference = BibleReference.parse(text, books)
      XCTAssertEqual(reference?.book.id, book, text)
      XCTAssertEqual(reference?.chapter, chapter, text)
      XCTAssertEqual(reference?.verse, verse, text)
    }
  }

  func testRejectsWhatIsNotAReference() {
    for text in ["", "xyz 3", "3 16", "juan 151", "juan 0", "jn 3 16 2"] { XCTAssertNil(BibleReference.parse(text, books), text) }
  }

  func testCA13ProjectsOneVerseAtATimeWithOnlyItsShortCitation() {
    let content = chapter.toProjectable()

    XCTAssertEqual(content.title, "Juan 3 · ABC")
    XCTAssertEqual(
      content.fragments,
      [
        Fragment(id: "verse-1", text: "Uno", citation: "Juan 3:1 · ABC"),
        Fragment(id: "verse-2", text: "Dos continúa", citation: "Juan 3:2-3 · ABC"),
      ])
  }

  func testTheServiceKeepsTheReferenceNeverTheText() {
    let reference = chapter.serviceReference(3)

    XCTAssertEqual(reference?.title, "Juan 3:2-3 · ABC")
    XCTAssertEqual(reference?.origin.id, "1/JHN.3.2-3")
    XCTAssertEqual(reference?.fragments, [])
    XCTAssertNil(chapter.serviceReference(9))
  }

  func testCA08FindsTheGroupThatHoldsAVerse() {
    XCTAssertEqual(chapter.verseWith(3)?.label, "2-3")
    XCTAssertNil(chapter.verseWith(4))
  }

  func testCA05TheSameChapterIsRecognizedInAnyVersion() {
    let isSame = { (module: String, id: String) in chapter.isSameReadingAs(ContentOrigin(module: module, id: id)) }

    XCTAssertTrue(isSame("bible", "1/JHN.3"))
    XCTAssertTrue(isSame("bible", "2/JHN.3"))
    XCTAssertFalse(isSame("bible", "1/JHN.31"))
    XCTAssertFalse(isSame("bible", "1/1JN.3"))
    XCTAssertFalse(isSame("songs", "1/JHN.3"))
  }

  func testCA12AVerseIdKeepsItsRangeAndTheOldOnesStillWork() {
    for (text, last) in [("7/JHN.3.16", 16), ("7/JHN.3.16-18", 18)] {
      let id = VerseId.tryParse(text)
      XCTAssertEqual(id?.verse, 16)
      XCTAssertEqual(id?.lastVerse, last)
      XCTAssertEqual(id.map { "\($0)" }, text)
    }
  }
}

final class BookSearchTests: XCTestCase {
  private func found(_ text: String) -> [String] { BookSearch.of(text, searchBooks).books.map { $0.id } }

  private func reference(_ text: String) -> String? {
    let search = BookSearch.of(text, searchBooks)
    guard let first = search.books.first, let result = search.referenceTo(first) else { return nil }
    return "\(result.chapter) \(result.verse.map(String.init) ?? "nil")"
  }

  func testCA02AccentsAndCapitalsDoNotMatter() {
    for text in ["exo", "Éxodo", " EXODO "] { XCTAssertEqual(found(text), ["EXO"], text) }
  }

  func testCA03TheClosestNameGoesFirst() {
    XCTAssertEqual(found("juan"), ["JHN", "1JN"])
    XCTAssertEqual(found("co"), ["COL", "1CO", "2CO"])
    XCTAssertEqual(found("corintios"), ["1CO", "2CO"])
    XCTAssertEqual(found("1 co").first, "1CO")
    XCTAssertEqual(found("1jn").first, "1JN")
  }

  func testCA04TheNumbersChooseTheChapterAndTheVerse() {
    XCTAssertEqual(reference("juan"), "1 nil")
    XCTAssertEqual(reference("juan 3"), "3 nil")
    XCTAssertEqual(reference("juan3"), "3 nil")
    XCTAssertEqual(reference("Juan 3:16"), "3 16")
    XCTAssertEqual(reference("1 juan 2"), "2 nil")
    XCTAssertEqual(reference("corintios 13"), "13 nil")
    XCTAssertEqual(reference("judas 5"), "1 5")
    XCTAssertNil(reference("juan 99"))
  }

  func testCA05CA06FindsNothingOrEverything() {
    XCTAssertTrue(found("xyz").isEmpty)
    XCTAssertEqual(found("").count, searchBooks.count)
    XCTAssertEqual(found("  ").count, searchBooks.count)
  }
}

final class PassageTests: XCTestCase {
  func testCA10TheOrderOfTheEndsDoesNotMatter() {
    for (from, to) in [(1, 4), (4, 1)] {
      let reference = passageChapter.passageReference(from, to)
      XCTAssertEqual(reference?.origin.id, "7/JHN.3.1-4")
      XCTAssertEqual(reference?.title, "Juan 3:1-4 · ABC")
    }
  }

  func testCA10ASingleVerseAndGroupedVersesKeepTheirNumber() {
    XCTAssertEqual(passageChapter.passageReference(4, 4)?.title, "Juan 3:4 · ABC")
    XCTAssertEqual(passageChapter.passageReference(2, 2)?.title, "Juan 3:2-3 · ABC")
    XCTAssertNil(passageChapter.passageReference(9, 9))
  }

  func testCA21APassageOnlyHoldsItsVersesAndStopsAtTheEnd() {
    let content = VerseId.tryParse("7/JHN.3.2-4").map(passageChapter.passageContent)

    XCTAssertEqual(content?.origin, passageChapter.toProjectable().origin)
    XCTAssertEqual(content?.fragments.map { $0.text }, ["Dos y tres", "Cuatro"])
    var state = applyCommand(
      ProjectionState(), .project(content: content ?? passageChapter.toProjectable(), fragmentId: BibleChapter.fragmentId(2)))
    for _ in 0..<3 { state = applyCommand(state, .next) }
    XCTAssertEqual(state.liveFragment?.text, "Cuatro")
  }
}

final class VerseIdTests: XCTestCase {
  func testCA10LooseVersesAreWrittenAndReadTheSameWay() {
    for (text, verses) in [("7/JHN.3.4", [4]), ("7/JHN.3.1-3", [1, 2, 3]), ("7/JHN.3.1-3,5,7-8", [1, 2, 3, 5, 7, 8])] {
      let id = VerseId.tryParse(text)
      XCTAssertEqual(id?.verses, verses, text)
      XCTAssertEqual(id.map { "\($0)" }, text)
    }
    for text in ["7/JHN.3.", "7/JHN.3.1,", "7/JHN.3.a", "JHN.3.1"] { XCTAssertNil(VerseId.tryParse(text), text) }
  }

  func testCA10JoiningFillsOnlyTheVersesThatWereChosen() throws {
    let loose = try XCTUnwrap(VerseId.tryParse("7/JHN.3.1,5"))
    let middle = try XCTUnwrap(VerseId.tryParse("7/JHN.3.3"))
    let far = try XCTUnwrap(VerseId.tryParse("7/JHN.3.9"))

    XCTAssertEqual(loose.joinedWith(middle)?.label, "1,3,5")
    XCTAssertNil(loose.joinedWith(far))
  }
}

final class WrittenCitationsTests: XCTestCase {
  private let citedBooks = everyBook(testament: .newer) { _ in 21 }

  private func found(_ text: String) -> [String] {
    citationsIn(text, citedBooks).map { "\($0.book.id) \($0.chapter):\($0.firstVerse)-\($0.lastVerse)" }
  }

  func test053RF7CitationsAreFoundInsideAText() {
    XCTAssertEqual(found("Antes de que lo buscáramos. 1 Juan 4:19"), ["1JN 4:19-19"])
    XCTAssertEqual(found("Hebreos 11:1-3 y Génesis 1:1, genesis 2:3"), ["HEB 11:1-3", "GEN 1:1-1", "GEN 2:3-3"])
    XCTAssertEqual(found("Salmo 19:1 (Jn 3:16)"), ["PSA 19:1-1", "JHN 3:16-16"])
    XCTAssertEqual(found("Cantar de los Cantares 2:4"), ["SNG 2:4-4"])
    XCTAssertEqual(found("Juan 3:16, Juan 3:16"), ["JHN 3:16-16"])
  }

  func test053RF7WhatIsNotACitationIsLeftAlone() {
    for text in ["Nos vemos a las 10:30", "Juan 99:1", "Juan 3:5-2", "Juan capítulo 3", "El amor 4:19", "3:16", "Juan 3:16:20"] {
      XCTAssertTrue(found(text).isEmpty, text)
    }
  }
}
