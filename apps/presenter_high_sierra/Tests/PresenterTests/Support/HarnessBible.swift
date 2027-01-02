import AppKit
import Core
import XCTest

@testable import Presenter

extension OperatorHarness {
  var chapterTitle: String? { context.bible.state.chapter?.title }

  var section: LibrarySection { context.workspace.state.section }

  var plan: [ProjectableContent] { context.servicePlan.state.plan.items.map { $0.content } }

  func field(_ placeholder: String) -> AppTextField? { views(AppTextField.self).first { $0.placeholder == placeholder } }

  var bibleSearch: AppTextField? { field("Juan 3 16 o palabras") }

  func enterText(_ field: AppTextField?, _ text: String, file: StaticString = #filePath, line: UInt = #line) {
    guard let field = field else { return XCTFail("no field", file: file, line: line) }
    _ = window.makeFirstResponder(field)
    field.stringValue = text
    (field.currentEditor() as? NSTextView)?.string = text
    field.controlTextDidChange(Notification(name: NSControl.textDidChangeNotification, object: field))
    settle()
  }

  func submit(_ field: AppTextField?) {
    guard let field = field else { return }
    field.onSubmit?(field.stringValue)
    settle()
  }

  func openChapter(_ text: String) {
    openSection(.bible)
    enterText(bibleSearch, text)
    submit(bibleSearch)
    settle(0.1)
  }

  func projectVerse(_ text: String, file: StaticString = #filePath, line: UInt = #line) {
    openChapter(text)
    press(Key.enter, "\r")
    XCTAssertNotNil(liveText, file: file, line: line)
  }

  func projectSong() {
    openSection(.songs)
    openContent(longSong)
    tapLine(3)
  }

  func command(_ keyCode: UInt16, _ characters: String = "", repeats: Int = 0) {
    flags(.command)
    key(keyCode, characters, modifiers: .command, type: .keyDown)
    settle()
    for _ in 0..<repeats { key(keyCode, characters, modifiers: .command, type: .keyDown, isRepeat: true) }
    key(keyCode, characters, modifiers: .command, type: .keyUp)
    flags([])
    settle()
  }

  func clear(repeats: Int = 0) { command(Key.delete, "\u{7F}", repeats: repeats) }

  func openServiceStep(_ step: ServiceStep) {
    tap(identified("service-step-\(step)"))
  }

  var hasSheet: Bool {
    let limit = Date().addingTimeInterval(1)
    while window.attachedSheet == nil && Date() < limit { settle(0.02) }
    return window.attachedSheet != nil
  }
}
