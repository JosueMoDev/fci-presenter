import AppKit
import Core
import XCTest

@testable import Presenter

final class FloatingPrompts: Prompts {
  private(set) var notices: [String] = []

  func notify(_ text: String) { notices.append(text) }

  func askWhereToProject(title: String) -> Deferred<ProjectionTarget?> { .value(nil) }

  func askWhereToTurnOn(title: String) -> Deferred<ProjectionTarget?> { .value(nil) }

  func askConfirmation(icon: AppIcon, title: String, message: String, confirmLabel: String) -> Deferred<Bool> {
    Presenter.askConfirmation(in: nil, icon: icon, title: title, message: message, confirmLabel: confirmLabel)
  }

  func askToFinish(hasOutputs: Bool) -> Deferred<CloseChoice> { Presenter.askToFinish(in: nil, hasOutputs: hasOutputs) }

  func showPoints(at pointId: String?) {}

  func showBookPicker() {}

  func showPassagePicker(confirmLabel: String) -> Deferred<ProjectableContent?> { .value(nil) }

  var questions: [QuestionSheet] { NSApp.windows.compactMap { $0 as? QuestionSheet }.filter { $0.isVisible } }

  func question(containing text: String) -> QuestionSheet? {
    questions.first { sheet in OperatorHarness.texts(in: sheet.contentView).contains { $0.contains(text) } }
  }

  func press(_ label: String, in sheet: QuestionSheet?, file: StaticString = #filePath, line: UInt = #line) {
    guard let button = OperatorHarness.view(labeled: label, in: sheet?.contentView) as? NSButton else {
      return XCTFail("no button \(label)", file: file, line: line)
    }
    button.performClick(nil)
  }

  func pressReturn(in sheet: QuestionSheet?) {
    guard
      let sheet = sheet,
      let event = NSEvent.keyEvent(
        with: .keyDown, location: .zero, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
        windowNumber: sheet.windowNumber, context: nil, characters: "\r", charactersIgnoringModifiers: "\r", isARepeat: false,
        keyCode: Key.enter)
    else { return }
    sheet.sendEvent(event)
  }
}
