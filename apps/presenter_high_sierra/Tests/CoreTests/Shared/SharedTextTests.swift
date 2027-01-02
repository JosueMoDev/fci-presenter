import Core
import XCTest

private let highlight: Set<TextFormat> = [.highlight]

final class ProjectableLinesTests: XCTestCase {
  func testABlankLineSeparatesTheProjectableLines() {
    XCTAssertEqual(projectableLines("Primera\nSegunda\n\nTercera"), ["Primera\nSegunda", "Tercera"])
  }

  func testPastedTextWithWindowsBreaksSpacesAndExtraBlanks() {
    XCTAssertEqual(projectableLines("\n\n Uno \r\nDos\r\n \t\r\n\r\n\r\nTres \n\n"), ["Uno\nDos", "Tres"])
  }

  func testATextWithoutContentHasNoLines() {
    XCTAssertTrue(projectableLines(" \n\n ").isEmpty)
  }
}

final class SearchTextTests: XCTestCase {
  func testIgnoresCaseAccentsAndPunctuation() {
    XCTAssertEqual(searchWords("¡Mi CORAZÓN, Señor!"), ["mi", "corazon", "senor"])
    XCTAssertEqual(searchWords("corazo\u{0301}n"), ["corazon"])
  }

  func testAcceptsUnfinishedWords() {
    XCTAssertTrue(matchesWords("Mi corazón canta", ["cor", "can"]))
    XCTAssertFalse(matchesWords("Mi corazón canta", ["razon"]))
  }

  func testFindsTheLineWithTheWordsOrWhereALongerPhraseStarts() {
    let lines = ["Canta mi alma", "Con todo el corazón", "Para siempre"]

    XCTAssertEqual(matchingLineIndex(lines, ["corazon"]), 1)
    XCTAssertEqual(matchingLineIndex(lines, ["corazon", "para"]), 1)
    XCTAssertNil(matchingLineIndex(lines, ["alma", "siempre"]))
  }
}

final class StyledTextTests: XCTestCase {
  private let plain = StyledText("Nada nos separa")
  private var marked: StyledText { plain.toggled(.highlight, 9, 15) }

  func test053RF4AFormatGoesOnAndOff() {
    XCTAssertEqual(marked.runs.map { $0.text }, ["Nada nos ", "separa"])
    XCTAssertEqual(marked.runs.last?.formats, highlight)
    XCTAssertEqual(marked.toggled(.highlight, 9, 15), plain)
    let half = marked.toggled(.highlight, 0, 12)
    XCTAssertEqual(half.runs.count, 1)
    XCTAssertEqual(half.runs.first?.formats, highlight)
    let both = marked.toggled(.bold, 5, 11)
    XCTAssertEqual(both.runs.map { $0.text }, ["Nada ", "nos ", "se", "para"])
    XCTAssertEqual(both.runs[2].formats, [.bold, .highlight])
  }

  func test053RF4TheCursorKnowsItsFormat() {
    XCTAssertTrue(marked.formatsIn(9, 9).isEmpty)
    XCTAssertEqual(marked.formatsIn(10, 10), highlight)
    XCTAssertTrue(marked.formatsIn(0, 15).isEmpty)
    XCTAssertEqual(marked.formatsIn(9, 15), highlight)
    XCTAssertTrue(StyledText("").formatsIn(0, 0).isEmpty)
  }

  func test053RF4WhatIsWrittenKeepsTheFormatAroundIt() {
    let highlighted = { (text: StyledText) in
      text.runs.filter { $0.formats.contains(.highlight) }.map { $0.text }.joined(separator: "|")
    }

    XCTAssertEqual(highlighted(marked.edited("Nada nos separará", caret: 17)), "separará")
    XCTAssertEqual(highlighted(marked.edited("Hoy nada nos separa")), "separa")
    XCTAssertEqual(highlighted(marked.edited("Nada nos para", caret: 9)), "para")
    XCTAssertEqual(highlighted(marked.edited("", caret: 0)), "")
    XCTAssertEqual(plain.edited("Nada nos separaX", caret: 16, typing: highlight).runs.last?.text, "X")
    let repeated = StyledText("aa").toggled(.bold, 1, 2)
    XCTAssertEqual(repeated.edited("aaa", caret: 1).runs.first?.text, "aa")
  }

  func test053RF4ItIsCutJoinedTrimmedAndStored() {
    XCTAssertEqual(marked.part(0, 11).joinedWith(marked.part(11)), marked)
    let spaced = StyledText("  Ya ", marks: [TextMark(format: .bold, start: 0, end: 5)])
    XCTAssertEqual(spaced.trimmed, StyledText("Ya", marks: [TextMark(format: .bold, start: 0, end: 2)]))
    XCTAssertEqual(StyledText("  ").trimmed, StyledText(""))
    XCTAssertEqual(StyledText.fromJson(marked.toJson()), marked)
    XCTAssertEqual(StyledText.fromJson("x"), StyledText(""))
    XCTAssertEqual(
      StyledText.fromJson([
        "text": "Ya",
        "marks": [["format": "bold", "start": 0, "end": 9], ["format": "other", "start": 0, "end": 1], 7],
      ]), StyledText("Ya"))
  }
}

final class AssetLocationTests: XCTestCase {
  func testTheFolderOfEachPath() {
    let cases = [
      ("/Users/a", "/Users/a/fci/assets"), ("/Volumes/USB/", "/Volumes/USB/fci/assets"), ("/", "/fci/assets"),
      ("/Users/a/fci", "/Users/a/fci/assets"), ("/Users/a/fci/assets", "/Users/a/fci/assets"),
      ("/Users/a/assets", "/Users/a/assets/fci/assets"),
    ]
    for (path, folder) in cases { XCTAssertEqual(AssetLocation(path: path).folder, folder, path) }
  }
}
