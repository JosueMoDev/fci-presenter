import AppKit
import Core
import XCTest

@testable import Presenter

private struct DamagedSession: Error {}

private final class MemorySessionStore: SessionStore {
  var session: Session?
  var fails = false

  func load() -> Deferred<Session?> { fails ? .failure(DamagedSession()) : .value(session) }

  func save(_ session: Session) -> Deferred<Void> {
    guard !fails else { return .failure(DamagedSession()) }
    self.session = session
    return .value(())
  }
}

final class SessionKeeperTests: XCTestCase {
  private var store: MemorySessionStore!

  override func setUp() { store = MemorySessionStore() }

  private func openApp() throws -> AppContext {
    let app = OperatorHarness(session: store)
    addTeardownBlock { app.close(self) }
    try awaited(app.keeper.keep())
    return app.context
  }

  private func pumpEventQueue() { RunLoop.main.run(until: Date().addingTimeInterval(0.05)) }

  func testWhatWasLiveAndTheBackgroundComeBack() throws {
    let before = try openApp()
    before.projection.project(longSong, longSong.fragments[3])
    before.background.select(.sunset)
    pumpEventQueue()

    let after = try openApp()

    XCTAssertEqual(after.projection.state.liveFragment, longSong.fragments[3])
    XCTAssertEqual(after.background.state, .sunset)
  }

  func testCA08WhatWasClearedDoesNotComeBack() throws {
    let before = try openApp()
    before.projection.project(longSong, longSong.fragments[3])
    before.projection.clear()
    pumpEventQueue()

    let after = try openApp()

    XCTAssertEqual(after.projection.state, ProjectionState())
  }

  func testALiveVerseComesBack() throws {
    let chapter = FakeBible.chapterOf(FakeBible.version, FakeBible.john, 3).toProjectable()
    let container = try openApp()
    container.projection.project(chapter, chapter.fragments[0])
    pumpEventQueue()

    let after = try openApp()

    XCTAssertEqual(after.projection.state.liveFragment, chapter.fragments[0])
  }

  func testADamagedSessionOrAFullDiskNeverStopsProjecting() throws {
    store.fails = true
    let container = try openApp()
    container.projection.project(longSong, longSong.fragments[0])
    pumpEventQueue()

    XCTAssertEqual(container.projection.state.liveFragment, longSong.fragments[0])
  }
}
