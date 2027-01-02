import AppKit
import Core
import XCTest

@testable import Presenter

final class ClearScreenTests: XCTestCase {
  private let ways: [(String, (OperatorHarness) -> Void)] = [("the button", { $0.tap("Limpiar") }), ("the command", { $0.clear() })]

  func testCA01CA02EachWayClearsTheVerseAndReturnsToGenesis() throws {
    for (name, use) in ways {
      let app = try openLibrary()
      app.projectVerse("juan 3 4")
      XCTAssertFalse(app.contains("Nada en vivo"), name)

      use(app)

      XCTAssertEqual(app.projection, ProjectionState(), name)
      XCTAssertTrue(app.contains("Nada en vivo"), name)
      XCTAssertEqual(app.chapterTitle, "Génesis 1", name)
      XCTAssertNil(app.context.bible.focus.state, name)
      XCTAssertEqual(app.section, .bible, name)
    }
  }

  func testCA02AVerseOfGenesis1AlsoLosesItsMark() throws {
    let app = try openLibrary()
    app.projectVerse("genesis 1 4")

    app.clear()

    XCTAssertEqual(app.chapterTitle, "Génesis 1")
    XCTAssertNil(app.context.bible.state.selection)
  }

  func testCA03ASongReturnsToItsListAndTheBibleStays() throws {
    let app = try openLibrary()
    app.openChapter("juan 3")
    app.projectSong()

    app.clear()

    XCTAssertEqual(app.projection, ProjectionState())
    XCTAssertNil(app.lineTile(3))
    XCTAssertTrue(app.views(LibraryTileView.self).contains { $0.accessibilityLabel()?.hasPrefix("Doce") == true })
    XCTAssertEqual(app.chapterTitle, "Juan 3")
  }

  func testCA04WhatWasPreparedApartStaysOpen() throws {
    let app = try openLibrary()
    app.projectVerse("juan 3 4")
    app.openChapter("marcos 2")

    app.clear()

    XCTAssertEqual(app.projection, ProjectionState())
    XCTAssertEqual(app.chapterTitle, "Marcos 2")
    app.projectSong()
    app.openContent(shortSong)
    app.clear()
    XCTAssertEqual(app.projection, ProjectionState())
    XCTAssertNotNil(app.lineTile(3))
  }

  func testCA05WithNothingLiveItClearsTheVisibleTab() throws {
    let app = try openLibrary()
    app.openChapter("juan 3")
    app.openSection(.songs)
    app.openContent(longSong)

    app.clear()

    XCTAssertNil(app.lineTile(1))
    XCTAssertEqual(app.chapterTitle, "Juan 3")
    app.openSection(.bible)
    app.clear()
    XCTAssertEqual(app.chapterTitle, "Génesis 1")
    XCTAssertEqual(app.projection, ProjectionState())
  }

  func testCA06NothingComesBackAfterClearing() throws {
    let app = try openLibrary()
    app.projectVerse("juan 3 4")
    app.pressHideText()

    app.clear()

    XCTAssertEqual(app.projection.mode, .normal)
    app.press(Key.down)
    app.press(Key.enter, "\r")
    app.pressHideText()
    app.pressHideText()
    XCTAssertEqual(app.projection, ProjectionState())
  }

  func testCA06AHalfWrittenNumberIsDiscarded() throws {
    let app = try openLibrary()
    app.projectSong()
    app.typeDigits("1")

    app.clear()

    XCTAssertNil(app.context.lineNumber.state)
  }

  func testCA07TheServiceKeepsEveryItemInItsOrder() throws {
    let app = try openLibrary()
    for verse in ["juan 3 4", "marcos 2 1"] {
      app.openChapter(verse)
      app.command(Key.enter, "\r")
    }
    let before = app.plan
    XCTAssertEqual(before.count, 2)
    app.openSection(.service)
    app.openServiceStep(.sermon)
    app.tap("Juan 3:4 · ABC")
    app.press(Key.enter, "\r")
    XCTAssertEqual(app.liveText, "Juan 3, texto 4.")

    app.clear()

    XCTAssertEqual(app.projection, ProjectionState())
    XCTAssertEqual(app.plan, before)
    XCTAssertEqual(app.section, .service)
    XCTAssertTrue(app.contains("Juan 3:4 · ABC"))
    XCTAssertTrue(app.contains("Marcos 2:1 · ABC"))
    XCTAssertEqual(app.chapterTitle, "Génesis 1")
    app.clear()
    XCTAssertEqual(app.plan, before)
  }

  func testCA07TheVersionStays() throws {
    let app = try openLibrary()
    app.projectVerse("juan 3")
    app.tap("XYZ")

    app.clear()

    XCTAssertEqual(app.context.bible.state.version?.id, "8")
  }

  func testCA09AFieldWithTextAndAnOpenWindowKeepItLive() throws {
    let app = try openLibrary()
    app.projectVerse("juan 3 4")
    let live = app.projection
    app.enterText(app.bibleSearch, "marcos")

    app.clear()

    XCTAssertEqual(app.bibleSearch?.stringValue, "")
    XCTAssertEqual(app.projection, live)
    app.command(Key.l, "l")
    XCTAssertTrue(app.hasSheet)
    app.clear()
    XCTAssertEqual(app.projection, live)
  }

  func testAHeldKeyClearsOnce() throws {
    let app = try openLibrary()
    app.openChapter("marcos 2")
    app.projectSong()
    app.openSection(.bible)

    app.clear(repeats: 4)

    XCTAssertEqual(app.projection, ProjectionState())
    XCTAssertEqual(app.chapterTitle, "Marcos 2")
  }

  func testCA11TheLetterTDoesNothing() throws {
    let app = try openLibrary()
    app.projectSong()
    let live = app.projection

    app.press(Key.t, "t")

    XCTAssertEqual(app.projection, live)
  }

  func testCA11OptionHidesTheTextAndBringsItBack() throws {
    let app = try openLibrary()
    app.projectSong()
    let live = app.projection

    app.pressHideText(repeats: 3)

    XCTAssertEqual(app.projection, live.with(mode: .textHidden))
    app.pressHideText()
    XCTAssertEqual(app.projection, live)
    app.pressHideText()
    app.pressHideText()
    XCTAssertEqual(app.projection, live)
    XCTAssertNotNil(app.lineTile(3))
  }

  func testCA11AFieldWithTextAndAnOpenWindowIgnoreOption() throws {
    let app = try openLibrary()
    app.projectVerse("juan 3 4")
    let live = app.projection
    app.enterText(app.bibleSearch, "juan marcos")
    if let editor = app.bibleSearch?.currentEditor() as? NSTextView { editor.setSelectedRange(NSRange(location: 11, length: 0)) }

    app.pressHideText()

    XCTAssertEqual(app.bibleSearch?.stringValue, "juan ")
    app.command(Key.l, "l")
    app.pressHideText()
    XCTAssertEqual(app.projection, live)
  }

  func testCA10ThereIsNoBlackScreenButton() throws {
    let app = try openLibrary()

    XCTAssertFalse(app.contains("Pantalla negra"))
    XCTAssertTrue(app.contains("Solo fondo"))
  }
}
