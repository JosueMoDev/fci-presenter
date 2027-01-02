import AppKit
import Core
import XCTest

@testable import Presenter

final class CloseGuardTests: XCTestCase {
  private let question = "Hay pantallas de proyección abiertas"
  private var app: OperatorHarness!
  private var prompts: FloatingPrompts!
  private var closeGuard: CloseGuard!

  override func setUpWithError() throws {
    app = OperatorHarness(displays: FakeDisplayGateway([]))
    prompts = FloatingPrompts()
    app.context.prompts = prompts
    closeGuard = CloseGuard(context: app.context, keeper: app.keeper)
    let ready = expectation(description: "ready")
    app.context.servicePlan.ready.whenDone { _ in ready.fulfill() }
    wait(for: [ready], timeout: 5)
  }

  override func tearDown() {
    prompts.questions.forEach { $0.orderOut(nil) }
    app.close(self)
  }

  private func openOutput() {
    app.context.outputs.toggle(hall)
    app.settle()
  }

  private func answer(_ asked: Deferred<Bool>) throws -> Bool {
    try awaited(asked)
  }

  func testCA04WithoutOutputsItClosesWithoutAsking() throws {
    XCTAssertTrue(try answer(closeGuard.confirmClose()))
    openOutput()
    openOutput()

    XCTAssertTrue(try answer(closeGuard.confirmClose()))
    app.settle()
    XCTAssertNil(prompts.question(containing: question))
  }

  func testCA05CancelingChangesNothingAndItCanAskAgain() throws {
    openOutput()
    app.context.projection.project(longSong, longSong.fragments[0])
    let live = app.projection

    for _ in 0..<2 {
      let asked = closeGuard.confirmClose()
      app.settle()
      let sheet = prompts.question(containing: question)
      XCTAssertNotNil(sheet)
      prompts.pressReturn(in: sheet)
      app.settle()
      XCTAssertFalse(try answer(asked))
    }

    XCTAssertEqual(app.projection, live)
    XCTAssertEqual(app.displays.calls, ["open hall"])
  }

  func testCA06ItClosesAfterConfirming() throws {
    openOutput()
    let asked = closeGuard.confirmClose()
    app.settle()

    prompts.press("Cerrar", in: prompts.question(containing: question))

    XCTAssertTrue(try answer(asked))
  }

  func testCA07InsistingDoesNotAskTwice() throws {
    openOutput()
    let asked = closeGuard.confirmClose()
    app.settle()

    XCTAssertFalse(try answer(closeGuard.confirmClose()))
    app.settle()
    XCTAssertEqual(prompts.questions.count, 1)
    prompts.press("Cancelar", in: prompts.question(containing: question))
    XCTAssertFalse(try answer(asked))
  }
}
