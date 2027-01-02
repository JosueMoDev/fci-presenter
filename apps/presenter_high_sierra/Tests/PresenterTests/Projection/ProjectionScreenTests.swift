import AppKit
import Core
import XCTest

@testable import Presenter

final class ProjectionScreenTests: XCTestCase {
  private func highlightedLines(_ app: OperatorHarness, _ lineCount: Int) -> [Int] {
    (1...lineCount).filter { app.lineTile($0)?.isAccessibilitySelected() == true }
  }

  func testCA08ShowsEveryFragmentNumberedFrom1() throws {
    let app = try openPanel()

    for (index, fragment) in longSong.fragments.enumerated() {
      let texts = OperatorHarness.texts(in: app.lineTile(index + 1))
      XCTAssertTrue(texts.contains("\(index + 1)"), "\(index + 1)")
      XCTAssertTrue(texts.contains(fragment.text), fragment.text)
    }
    XCTAssertNil(app.lineTile(longSong.fragments.count + 1))
  }

  func testCA09AClickPutsOnlyThatFragmentLiveAndHighlighted() throws {
    let app = try openPanel()
    XCTAssertEqual(highlightedLines(app, 12), [])

    app.tapLine(2)
    XCTAssertEqual(app.liveText, "Doce, texto 2")
    XCTAssertEqual(highlightedLines(app, 12), [2])
    app.tapLine(7)
    XCTAssertEqual(app.liveText, "Doce, texto 7")
    XCTAssertEqual(highlightedLines(app, 12), [7])
  }

  func testCA10OpeningAnotherContentKeepsWhatIsLive() throws {
    let app = try openPanel()
    app.tapLine(2)
    let before = app.projection

    app.openContent(shortSong)

    XCTAssertNil(app.lineTile(4))
    XCTAssertEqual(app.projection, before)
    XCTAssertEqual(highlightedLines(app, 3), [])
    XCTAssertTrue(app.contains("Preparado: Doce"))
    app.openContent(longSong)
    XCTAssertEqual(highlightedLines(app, 12), [2])
  }

  func testCA17EachControlTurnsTextHiddenOnAndOff() throws {
    let controls: [(String, (OperatorHarness) -> Void)] = [("⌥⌫", { $0.pressHideText() }), ("the Solo fondo button", { $0.tap("Solo fondo") })]
    for (name, use) in controls {
      let app = try openPanel()
      app.tapLine(2)

      use(app)
      XCTAssertEqual(app.projection.mode, .textHidden, name)
      use(app)

      XCTAssertEqual(app.projection.mode, .normal, name)
      XCTAssertEqual(app.liveText, "Doce, texto 2", name)
    }
  }

  func testTheAnteriorAndSiguienteButtonsMoveTheLiveFragment() throws {
    let app = try openPanel()
    app.tapLine(2)

    app.tap("Siguiente")
    XCTAssertEqual(app.liveText, "Doce, texto 3")
    app.tap("Anterior")
    XCTAssertEqual(app.liveText, "Doce, texto 2")
  }
}
