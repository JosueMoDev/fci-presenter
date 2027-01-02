import AppKit
import Core
import Infrastructure
import XCTest

@testable import Presenter

final class OperatorHarness {
  let storage = LibraryStorage.inMemory()
  let bible: FakeBible
  let displays: FakeDisplayGateway
  let assets: FakeAssetStore
  let locations = FakeLocations()
  let fakeAlarm = FakeAlarm()
  let context: AppContext
  let keeper: SessionKeeper
  let startup: StartupController
  let window: OperatorWindow

  init(bible: FakeBible = FakeBible(settings: FakeBible.ready), displays: FakeDisplayGateway = FakeDisplayGateway(), size: NSSize = NSSize(width: 1400, height: 1000), session: SessionStore? = nil,
    service: ServicePlanRepository? = nil, assets: FakeAssetStore = FakeAssetStore(), alarm: Alarm? = nil, now: (() -> Date)? = nil
  ) {
    self.bible = bible
    self.displays = displays
    self.assets = assets
    OperatorHarness.launchOnce()
    let ports = AppPorts(
      songs: storage.songs, announcements: storage.announcements, servicePlan: service ?? storage.servicePlan, settings: bible, session: session ?? storage.session,
      bibles: bible, locations: locations, assets: assets, pdfReader: FakePdfReader(), displays: displays, alarm: alarm ?? fakeAlarm,
      now: now ?? Date.init)
    context = AppContext(ports: ports)
    keeper = SessionKeeper(context: context)
    startup = StartupController(context: context, keeper: keeper)
    window = OperatorWindow(context: context, startup: startup, closeGuard: CloseGuard(context: context, keeper: keeper))
    window.setContentSize(size)
  }

  var hasScreen: Bool { !NSScreen.screens.isEmpty }

  private static var isLaunched = false

  static func launchOnce() {
    guard !isLaunched else { return }
    isLaunched = true
    SheetStand.install()
    let application = NSApplication.shared
    _ = application.setActivationPolicy(.accessory)
    application.finishLaunching()
  }

  func open(_ test: XCTestCase, songs: [Song] = [], withStartup: Bool = true) throws {
    for song in songs { try test.awaited(storage.songs.save(song)) }
    let ready = test.expectation(description: "ready")
    Deferred.all([context.settings.ready.ignoringValue(), context.servicePlan.ready.ignoringValue()]).whenDone { _ in ready.fulfill() }
    test.wait(for: [ready], timeout: 5)
    let size = window.frame.size
    window.orderFrontRegardless()
    window.setFrame(NSRect(origin: window.frame.origin, size: size), display: true)
    if withStartup {
      startup.start()
    } else {
      startup.store.update {
        $0.progress = 1
        $0.isFinished = true
      }
    }
    try waitUntil(test, "startup") { self.startup.state.isFinished && self.window.onKeyDown != nil }
    settle()
  }

  func close(_ test: XCTestCase) {
    window.onClosed = nil
    window.orderOut(nil)
    _ = try? test.awaited(storage.close())
  }

  func settle(_ seconds: TimeInterval = 0.05) {
    RunLoop.main.run(until: Date().addingTimeInterval(seconds))
    var last = snapshot
    var calm = 0
    let limit = Date().addingTimeInterval(1)
    while calm < 2 && Date() < limit {
      RunLoop.main.run(until: Date().addingTimeInterval(0.02))
      let now = snapshot
      calm = now == last ? calm + 1 : 0
      last = now
    }
    window.contentView?.layoutSubtreeIfNeeded()
    window.display()
  }

  func pause(until moment: Date) {
    RunLoop.main.run(until: moment)
    window.contentView?.layoutSubtreeIfNeeded()
  }

  private var snapshot: String {
    [
      "\(context.projection.state)", "\(context.apart.state)", "\(context.outputs.state)", "\(context.workspace.state)",
      "\(context.servicePlan.state)", "\(context.bible.state.chapter?.title ?? "")", "\(window.attachedSheet != nil)",
    ].joined(separator: "|")
  }

  func waitUntil(_ test: XCTestCase, _ what: String, timeout: TimeInterval = 5, _ condition: @escaping () -> Bool) throws {
    let limit = Date().addingTimeInterval(timeout)
    while !condition() {
      if Date() > limit { throw HarnessFailure(message: "never: \(what)") }
      RunLoop.main.run(until: Date().addingTimeInterval(0.01))
    }
  }

  func press(_ keyCode: UInt16, _ characters: String = "", modifiers: NSEvent.ModifierFlags = []) {
    for type in [NSEvent.EventType.keyDown, .keyUp] {
      guard
        let event = NSEvent.keyEvent(
          with: type, location: .zero, modifierFlags: modifiers, timestamp: ProcessInfo.processInfo.systemUptime,
          windowNumber: keyTarget.windowNumber, context: nil, characters: characters, charactersIgnoringModifiers: characters,
          isARepeat: false, keyCode: keyCode)
      else { continue }
      deliver(event)
    }
    settle()
  }

  var texts: [String] { OperatorHarness.texts(in: window.contentView) }

  func contains(_ text: String) -> Bool { texts.contains { $0.contains(text) } }

  static func texts(in view: NSView?) -> [String] {
    guard let view = view, !view.isHidden else { return [] }
    var found: [String] = []
    if let field = view as? NSTextField { found.append(field.stringValue) }
    if let button = view as? NSButton { found.append(button.title) }
    if let text = view as? NSTextView { found.append(text.string) }
    if let label = view.accessibilityLabel() { found.append(label) }
    return found + view.subviews.flatMap { texts(in: $0) }
  }

  func views<View: NSView>(_ type: View.Type, in root: NSView? = nil) -> [View] {
    OperatorHarness.views(type, in: root ?? window.contentView)
  }

  static func views<View: NSView>(_ type: View.Type, in view: NSView?) -> [View] {
    guard let view = view, !view.isHidden else { return [] }
    let own: [View] = (view as? View).map { [$0] } ?? []
    return own + view.subviews.flatMap { views(type, in: $0) }
  }

  func identified(_ identifier: String) -> NSView? { OperatorHarness.identified(identifier, in: window.contentView) }

  static func identified(_ identifier: String, in view: NSView?) -> NSView? {
    guard let view = view, !view.isHidden else { return nil }
    if view.accessibilityIdentifier() == identifier { return view }
    for child in view.subviews { if let found = identified(identifier, in: child) { return found } }
    return nil
  }
}

struct HarnessFailure: Error {
  let message: String
}
