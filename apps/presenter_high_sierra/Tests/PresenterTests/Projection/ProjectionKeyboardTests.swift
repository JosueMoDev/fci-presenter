import AppKit
import Core
import XCTest

@testable import Presenter

final class ProjectionKeyboardTests: XCTestCase {
  func testCA11EachArrowMovesTheLiveContent() throws {
    for (arrow, expected) in [(Key.down, "Doce, texto 6"), (Key.right, "Doce, texto 6"), (Key.up, "Doce, texto 4"), (Key.left, "Doce, texto 4")] {
      let app = try openPanel()
      app.tapLine(5)
      app.openContent(shortSong)
      app.press(arrow)
      XCTAssertEqual(app.liveText, expected, "\(arrow)")
    }
  }

  func testCA12AnUnambiguousNumberIsProjectedAtOnce() throws {
    let app = try openPanel()

    app.typeDigits("5")

    XCTAssertEqual(app.liveText, "Doce, texto 5")
    XCTAssertFalse(app.hasPendingNumber)
  }

  func testCA12NumbersUseTheOpenContent() throws {
    let app = try openPanel()
    app.tapLine(5)
    app.openContent(shortSong)

    app.typeDigits("1")

    XCTAssertEqual(app.liveText, "Tres, texto 1")
  }

  func testCA13AnAmbiguousNumberWaitsForEnter() throws {
    let app = try openPanel()

    app.typeDigits("1")

    XCTAssertNil(app.liveText)
    XCTAssertTrue(app.hasPendingNumber)
    app.press(Key.enter, "\r")
    XCTAssertEqual(app.liveText, "Doce, texto 1")
    XCTAssertFalse(app.hasPendingNumber)
  }

  func testCA13AnAmbiguousNumberAcceptsAnotherDigit() throws {
    let app = try openPanel()

    app.typeDigits("12")

    XCTAssertEqual(app.liveText, "Doce, texto 12")
    XCTAssertFalse(app.hasPendingNumber)
  }

  func testCA14AMissingNumberProjectsNothing() throws {
    let app = try openPanel()
    app.openContent(shortSong)

    app.typeDigits("904")

    XCTAssertNil(app.liveText)
    XCTAssertFalse(app.hasPendingNumber)
  }

  func testCA14AMissingNumberKeepsThePendingOne() throws {
    let app = try openPanel()

    app.typeDigits("15")

    XCTAssertNil(app.liveText)
    XCTAssertTrue(app.hasPendingNumber)
    app.press(Key.enter, "\r")
    XCTAssertEqual(app.liveText, "Doce, texto 1")
  }

  func testEnterWithoutAPendingNumberDoesNothing() throws {
    let app = try openPanel()

    app.press(Key.enter, "\r")

    XCTAssertEqual(app.projection, ProjectionState())
  }

  func testCA15EachActionDiscardsThePendingNumber() throws {
    let actions: [(String, (OperatorHarness) -> Void)] = [
      ("Esc", { $0.press(Key.escape, "\u{1B}") }), ("an arrow", { $0.press(Key.down) }), ("⌥⌫", { $0.pressHideText() }),
      ("a click on a line", { $0.tapLine(7) }), ("a click on a button", { $0.tap("Solo fondo") }),
      ("opening another content", { $0.openContent(shortSong) }),
    ]
    for (name, act) in actions {
      let app = try openPanel()
      app.typeDigits("1")
      XCTAssertTrue(app.hasPendingNumber, name)

      act(app)

      XCTAssertFalse(app.hasPendingNumber, name)
      let live = app.liveText
      app.press(Key.enter, "\r")
      XCTAssertEqual(app.liveText, live, name)
      XCTAssertNotEqual(live, "Doce, texto 1", name)
    }
  }

  func testCA15ItExpires3SecondsAfterTheLastValidDigit() throws {
    let app = try openPanel()
    let typed = Date()
    app.typeDigits("1")

    app.pause(until: typed.addingTimeInterval(2.9))
    XCTAssertTrue(app.hasPendingNumber)
    app.typeDigits("9")
    app.pause(until: typed.addingTimeInterval(3.1))

    XCTAssertFalse(app.hasPendingNumber)
    XCTAssertNil(app.liveText)
  }

  func testCA16TypingInATextFieldChangesNothingLive() throws {
    let app = try openPanel()
    app.typeDigits("5")
    XCTAssertEqual(app.projection.liveFragment?.id, "line-5")
    let before = app.projection
    let field = AppTextField(placeholder: "Campo")
    field.frame = NSRect(x: 0, y: 0, width: 200, height: 24)
    app.window.contentView?.addSubview(field)

    XCTAssertTrue(app.window.makeFirstResponder(field))
    app.typeDigits("7")
    app.press(Key.t, "t")
    app.press(Key.down)
    app.press(Key.enter, "\r")

    XCTAssertEqual(app.projection, before)
  }

  func testCA24TheKeyboardStillWorksAfterEachButton() throws {
    for button in ["Anterior", "Siguiente", "Solo fondo"] {
      let app = try openPanel()
      app.tapLine(5)
      app.tap(button)
      let afterClick = app.projection

      app.press(Key.enter, "\r")
      XCTAssertEqual(app.projection, afterClick, button)
      app.typeDigits("8")
      XCTAssertEqual(app.liveText, "Doce, texto 8", button)
      app.press(Key.down)
      XCTAssertEqual(app.liveText, "Doce, texto 9", button)
      app.pressHideText()
      XCTAssertEqual(app.projection.mode, .textHidden, button)
    }
  }

  func testCA25IgnoresKeysWithModifiers() throws {
    for modifier in [NSEvent.ModifierFlags.command, .control, .option] {
      let app = try openPanel()
      app.tapLine(5)
      let before = app.projection

      app.flags(modifier)
      app.press(Key.down, modifiers: modifier)
      app.press(Key.t, "t", modifiers: modifier)
      app.press(Key.digits[7], "7", modifiers: modifier)
      app.flags([])

      XCTAssertEqual(app.projection, before, "\(modifier)")
    }
  }

  func testCA25HoldingAnArrowMovesOnlyOnce() throws {
    let app = try openPanel()
    app.tapLine(5)

    app.key(Key.down, modifiers: [], type: .keyDown)
    app.key(Key.down, modifiers: [], type: .keyDown, isRepeat: true)
    app.key(Key.down, modifiers: [], type: .keyDown, isRepeat: true)
    app.key(Key.down, modifiers: [], type: .keyUp)
    app.settle()

    XCTAssertEqual(app.liveText, "Doce, texto 6")
  }
}
