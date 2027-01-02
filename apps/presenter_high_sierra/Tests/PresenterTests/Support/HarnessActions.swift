import AppKit
import Core
import XCTest

@testable import Presenter

enum Key {
  static let down: UInt16 = 125
  static let up: UInt16 = 126
  static let left: UInt16 = 123
  static let right: UInt16 = 124
  static let enter: UInt16 = 36
  static let escape: UInt16 = 53
  static let delete: UInt16 = 51
  static let tab: UInt16 = 48
  static let space: UInt16 = 49
  static let t: UInt16 = 17
  static let l: UInt16 = 37
  static let p: UInt16 = 35
  static let digits: [UInt16] = [29, 18, 19, 20, 21, 23, 22, 26, 28, 25]
}

extension OperatorHarness {
  var keyTarget: NSWindow { window.attachedSheet ?? window }

  var projection: ProjectionState { context.projection.state }

  var liveText: String? { projection.liveFragment?.text }

  func key(_ keyCode: UInt16, _ characters: String = "", modifiers: NSEvent.ModifierFlags = [], type: NSEvent.EventType, isRepeat: Bool = false) {
    guard
      let event = NSEvent.keyEvent(
        with: type, location: .zero, modifierFlags: modifiers, timestamp: ProcessInfo.processInfo.systemUptime,
        windowNumber: keyTarget.windowNumber, context: nil, characters: characters, charactersIgnoringModifiers: characters,
        isARepeat: isRepeat, keyCode: keyCode)
    else { return }
    deliver(event)
  }

  func deliver(_ event: NSEvent) {
    let target = keyTarget
    if event.type == .keyDown, target.performKeyEquivalent(with: event) { return }
    target.sendEvent(event)
  }

  func flags(_ modifiers: NSEvent.ModifierFlags) {
    guard
      let event = NSEvent.keyEvent(
        with: .flagsChanged, location: .zero, modifierFlags: modifiers, timestamp: ProcessInfo.processInfo.systemUptime,
        windowNumber: keyTarget.windowNumber, context: nil, characters: "", charactersIgnoringModifiers: "", isARepeat: false,
        keyCode: 58)
    else { return }
    keyTarget.sendEvent(event)
  }

  func typeDigits(_ digits: String) {
    for digit in digits { if let value = digit.wholeNumberValue { press(Key.digits[value], String(digit)) } }
  }

  func pressHideText(repeats: Int = 0) {
    key(Key.delete, "\u{7F}", modifiers: .option, type: .keyDown)
    for _ in 0..<repeats { key(Key.delete, "\u{7F}", modifiers: .option, type: .keyDown, isRepeat: true) }
    key(Key.delete, "\u{7F}", modifiers: .option, type: .keyUp)
    settle()
  }

  func view(labeled label: String) -> NSView? { OperatorHarness.view(labeled: label, in: window.contentView) }

  static func view(labeled label: String, in view: NSView?) -> NSView? {
    guard let view = view, !view.isHidden else { return nil }
    let isLabel = (view as? NSTextField).map { !$0.isEditable && $0.stringValue == label } ?? false
    if view.accessibilityLabel() == label || (view as? NSButton)?.title == label || view.toolTip == label || isLabel { return view }
    for child in view.subviews { if let found = self.view(labeled: label, in: child) { return found } }
    return nil
  }

  func tap(_ target: NSView?, file: StaticString = #filePath, line: UInt = #line) {
    guard let target = target else { return XCTFail("nothing to tap", file: file, line: line) }
    window.contentView?.layoutSubtreeIfNeeded()
    if let button = target as? NSButton {
      window.onPointerDown?()
      if button.isEnabled { button.performClick(nil) }
      return settle()
    }
    let point = target.convert(NSPoint(x: target.bounds.midX, y: target.bounds.midY), to: nil)
    guard let frame = window.contentView?.superview, let hit = frame.hitTest(point) else {
      return XCTFail("nothing under the pointer", file: file, line: line)
    }
    window.onPointerDown?()
    if let control = OperatorHarness.control(containing: hit) {
      control.performClick(nil)
    } else {
      let events = [NSEvent.EventType.leftMouseDown, .leftMouseUp].compactMap { type in
        NSEvent.mouseEvent(
          with: type, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
          windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)
      }
      guard events.count == 2 else { return XCTFail("no mouse events", file: file, line: line) }
      hit.mouseDown(with: events[0])
      hit.mouseUp(with: events[1])
    }
    settle()
  }

  static func control(containing view: NSView) -> NSControl? {
    var current: NSView? = view
    while let candidate = current {
      if let control = candidate as? NSButton, control.isEnabled { return control }
      if candidate is NSTableView { return nil }
      current = candidate.superview
    }
    return nil
  }

  func tap(_ label: String, file: StaticString = #filePath, line: UInt = #line) {
    tap(view(labeled: label), file: file, line: line)
  }

  func lineTile(_ number: Int) -> NSView? {
    views(FragmentTileView.self).first { $0.accessibilityLabel()?.hasPrefix("Línea \(number):") == true }
  }

  func tapLine(_ number: Int, file: StaticString = #filePath, line: UInt = #line) { tap(lineTile(number), file: file, line: line) }

  var hasPendingNumber: Bool { contains("Enter para proyectar") }

  func openSection(_ section: LibrarySection) { tap(section.label) }

  func openContent(_ content: ProjectableContent, file: StaticString = #filePath, line: UInt = #line) {
    if let back = view(labeled: "Volver") { tap(back) }
    let tile = views(LibraryTileView.self).first { $0.accessibilityLabel()?.hasPrefix(content.title) == true }
    tap(tile, file: file, line: line)
  }
}

private func sampleSong(_ lines: Int, id: String, title: String) -> Song {
  Song(id: id, title: title, lyrics: (1...lines).map { "\(title), texto \($0)" }.joined(separator: "\n\n"))
}

let longSongEntity = sampleSong(12, id: "song", title: "Doce")
let shortSongEntity = sampleSong(3, id: "short", title: "Tres")
let longSong = longSongEntity.toProjectable()
let shortSong = shortSongEntity.toProjectable()

extension XCTestCase {
  func openLibrary(displays: FakeDisplayGateway = FakeDisplayGateway(), songs: [Song] = [longSongEntity, shortSongEntity]) throws -> OperatorHarness {
    let app = OperatorHarness(displays: displays, size: NSSize(width: 1400, height: 1400))
    addTeardownBlock { app.close(self) }
    try app.open(self, songs: songs, withStartup: false)
    app.openSection(.songs)
    return app
  }

  func openPanel(displays: FakeDisplayGateway = FakeDisplayGateway()) throws -> OperatorHarness {
    let app = try openLibrary(displays: displays)
    app.openContent(longSong)
    return app
  }
}

extension OperatorHarness {
  func card(_ id: String) -> NSView? { identified("output-card-\(id)") }

  func inCard(_ id: String, _ label: String) -> NSView? { OperatorHarness.view(labeled: label, in: card(id)) }

  func cardHas(_ id: String, _ text: String) -> Bool { OperatorHarness.texts(in: card(id)).contains(text) }

  func pressInCard(_ id: String, _ label: String, file: StaticString = #filePath, line: UInt = #line) {
    tap(inCard(id, label), file: file, line: line)
  }

  func isToggleEnabled(_ id: String) -> Bool {
    (OperatorHarness.identified("output-toggle", in: card(id)) as? NSButton)?.isEnabled ?? false
  }

  func openOutputs(_ displays: FakeDisplayGateway) {
    openContent(longSong)
    tapLine(1)
    displays.connect([monitor, tablet])
    settle()
  }
}

extension OperatorHarness {
  func tapKey(_ keyCode: UInt16, _ characters: String = "", holding modifier: NSEvent.ModifierFlags = []) {
    if !modifier.isEmpty { flags(modifier) }
    key(keyCode, characters, modifiers: modifier, type: .keyDown)
    key(keyCode, characters, modifiers: modifier, type: .keyUp)
    if !modifier.isEmpty { flags([]) }
    settle()
  }

  var sheet: NSWindow? {
    settle()
    return window.attachedSheet
  }

  func inSheet(_ label: String) -> NSView? { OperatorHarness.view(labeled: label, in: window.attachedSheet?.contentView) }

  func identifiedInSheet(_ identifier: String) -> NSView? {
    OperatorHarness.identified(identifier, in: window.attachedSheet?.contentView)
  }

  func tapInSheet(_ target: NSView?, file: StaticString = #filePath, line: UInt = #line) {
    guard let button = target as? NSButton else { return XCTFail("nothing to tap in the sheet", file: file, line: line) }
    button.performClick(nil)
    settle()
  }

  func shown(_ outputId: String) -> String? {
    guard let card = card(outputId) else { return nil }
    let live = OperatorHarness.views(LiveOutputView.self, in: card).first
    return live?.canvas.scene?.state.liveFragment?.text
  }

  func shownMode(_ outputId: String) -> ProjectionMode? {
    guard let card = card(outputId) else { return nil }
    return OperatorHarness.views(LiveOutputView.self, in: card).first?.canvas.scene?.state.mode
  }

  func expectShown(_ texts: [String: String?], file: StaticString = #filePath, line: UInt = #line) {
    for (id, text) in texts.sorted(by: { $0.key < $1.key }) { XCTAssertEqual(shown(id), text, id, file: file, line: line) }
  }

  func resize(_ size: NSSize) {
    window.setContentSize(size)
    settle()
  }
}

extension XCTestCase {
  func openOutputCards(_ outputs: [Output], window: NSSize = NSSize(width: 1280, height: 800)) throws -> OperatorHarness {
    let displays = FakeDisplayGateway([])
    let app = try openPanel(displays: displays)
    app.tapLine(1)
    app.resize(window)
    displays.connect(outputs)
    app.settle()
    return app
  }
}

extension OperatorHarness {
  func frameOf(_ view: NSView?) -> NSRect {
    guard let view = view else { return .zero }
    return view.convert(view.bounds, to: nil)
  }

  func statusLabel(_ id: String, _ text: String) -> AppLabel? {
    OperatorHarness.views(AppLabel.self, in: identified("output-status-\(id)")).first { $0.stringValue == text }
  }

  func drawing(_ id: String) -> LiveOutputView? { identified("output-drawing-\(id)") as? LiveOutputView }
}

func contrast(_ one: NSColor, _ other: NSColor) -> CGFloat {
  func luminance(_ color: NSColor) -> CGFloat {
    guard let rgb = color.usingColorSpace(.sRGB) else { return 0 }
    func channel(_ value: CGFloat) -> CGFloat { value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4) }
    return 0.2126 * channel(rgb.redComponent) + 0.7152 * channel(rgb.greenComponent) + 0.0722 * channel(rgb.blueComponent)
  }
  let lights = [luminance(one), luminance(other)].sorted()
  return (lights[1] + 0.05) / (lights[0] + 0.05)
}
