import AppKit
import Core
import XCTest

@testable import Presenter

final class StuckOutputsTests: XCTestCase {
  private let failure = "No se pudo cambiar la salida. Intenta de nuevo."

  private func openOutputs(_ displays: FakeDisplayGateway) throws -> OperatorHarness {
    let app = try openLibrary(displays: displays, songs: [longSongEntity])
    app.openOutputs(displays)
    return app
  }

  func test025CA01CA02CA08AStuckOutputOnlyBlocksItself() throws {
    let displays = FakeDisplayGateway([])
    let app = try openOutputs(displays)
    let live = app.projection
    let answer = displays.stick("monitor")

    app.pressInCard("monitor", "Proyectar")

    XCTAssertFalse(app.isToggleEnabled("monitor"))
    XCTAssertTrue(app.isToggleEnabled("tablet"))
    app.pressInCard("tablet", "Proyectar")
    XCTAssertNotNil(app.inCard("tablet", "Dejar de proyectar"))
    app.pressInCard("tablet", "Dejar de proyectar")
    app.pressInCard("tablet", "Proyectar")
    XCTAssertFalse(app.isToggleEnabled("monitor"))
    answer(false)
    displays.stuck = [:]
    app.settle()
    XCTAssertTrue(app.contains(failure))
    XCTAssertNotNil(app.inCard("tablet", "Dejar de proyectar"))
    XCTAssertEqual(app.projection, live)
    app.pressInCard("monitor", "Proyectar")
    XCTAssertFalse(app.contains(failure))
    XCTAssertNotNil(app.inCard("monitor", "Dejar de proyectar"))
  }

  func test025CA01CA02ClosingCanBeStuckToo() throws {
    let displays = FakeDisplayGateway([])
    let app = try openOutputs(displays)
    app.pressInCard("monitor", "Proyectar")
    let answer = displays.stick("monitor")

    app.pressInCard("monitor", "Dejar de proyectar")

    XCTAssertFalse(app.isToggleEnabled("monitor"))
    XCTAssertTrue(app.isToggleEnabled("tablet"))
    answer(false)
    app.settle()
    XCTAssertTrue(app.contains(failure))
    XCTAssertNotNil(app.inCard("monitor", "Proyectar"))
    XCTAssertTrue(app.isToggleEnabled("monitor"))
  }

  func test025CA03AnUnexpectedErrorDoesNotBlockTheButtons() throws {
    let displays = FakeDisplayGateway([])
    displays.broken.insert("monitor")
    let app = try openOutputs(displays)

    app.pressInCard("monitor", "Proyectar")

    XCTAssertTrue(app.contains(failure))
    for id in ["monitor", "tablet"] { XCTAssertTrue(app.isToggleEnabled(id), id) }
  }

  func test025CA07AReconnectedOutputKeepsWorking() throws {
    let displays = FakeDisplayGateway([])
    let app = try openOutputs(displays)
    for id in ["monitor", "tablet"] { app.pressInCard(id, "Proyectar") }
    let live = app.projection

    displays.connect([tablet])
    app.settle()
    displays.connect([monitor, tablet])
    app.settle()

    XCTAssertEqual(app.projection, live)
    app.pressInCard("monitor", "Dejar de proyectar")
    app.pressInCard("monitor", "Proyectar")
    for id in ["monitor", "tablet"] { XCTAssertNotNil(app.inCard(id, "Dejar de proyectar"), id) }
  }

  func test025CA11NothingProjectsWhenTheAppOpensAgain() throws {
    let first = try openOutputs(FakeDisplayGateway([]))
    for id in ["monitor", "tablet"] { first.pressInCard(id, "Proyectar") }
    first.close(self)

    let reopened = FakeDisplayGateway([])
    let app = try openOutputs(reopened)

    XCTAssertEqual(reopened.calls, [])
    for id in ["monitor", "tablet"] {
      XCTAssertNotNil(app.inCard(id, "Proyectar"), id)
      XCTAssertTrue(app.cardHas(id, "Sin proyectar"), id)
    }
  }
}
