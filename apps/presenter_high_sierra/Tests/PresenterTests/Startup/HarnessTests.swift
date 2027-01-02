import AppKit
import Core
import XCTest

@testable import Presenter

final class HarnessTests: XCTestCase {
  func testTheOperatorWindowOpensAfterTheFlame() throws {
    let app = OperatorHarness()
    defer { app.close(self) }

    try app.open(self, songs: [Song(id: "s", title: "Canta", lyrics: "Uno\n\nDos")])

    XCTAssertTrue(app.startup.state.isFinished)
    for text in ["Música", "Biblia", "Mi servicio", "Ajustes", "Salón", "Preparado: Bienvenida"] {
      XCTAssertTrue(app.contains(text), text)
    }
  }
}
