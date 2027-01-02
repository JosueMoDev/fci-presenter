import AppKit
import Core
import XCTest

@testable import Presenter

private let television = Output(id: "tv", name: "Samsung 6 Series (55)", width: 1920, height: 1080, connection: .airPlay)
private let screenMonitor = Output(id: "monitor", name: "PA278QV", width: 2560, height: 1440, connection: .cable)
private let projector = Output(id: "projector", name: "Proyector", width: 1920, height: 1080)

final class OutputCardsFitTests: XCTestCase {
  private func panel(_ app: OperatorHarness) -> LivePanelView? { app.views(LivePanelView.self).first }

  private func scroll(_ app: OperatorHarness) -> NSScrollView? {
    OperatorHarness.views(NSScrollView.self, in: panel(app)).first { scroll in
      scroll.documentView.map { !OperatorHarness.views(OutputGridView.self, in: $0).isEmpty } ?? false
    }
  }

  private func maxScrollExtent(_ app: OperatorHarness) -> CGFloat {
    guard let scroll = scroll(app), let document = scroll.documentView else { return .infinity }
    return max(0, document.frame.height - scroll.contentView.bounds.height)
  }

  private func toggle(_ app: OperatorHarness, _ id: String) -> NSView? {
    OperatorHarness.identified("output-toggle", in: app.card(id))
  }

  func test027CA25CardsFitWholeInEveryWindow() throws {
    let windows = [
      NSSize(width: 1032, height: 700), NSSize(width: 1180, height: 700), NSSize(width: 1280, height: 772), NSSize(width: 1440, height: 810),
      NSSize(width: 1512, height: 890), NSSize(width: 1920, height: 990), NSSize(width: 2560, height: 1350),
    ]
    for window in windows {
      for outputs in [[television], [television, screenMonitor]] {
        let name = "\(outputs.count) \(window)"
        let app = try openOutputCards(outputs, window: window)
        XCTAssertEqual(maxScrollExtent(app), 0, name)
        let panelFrame = app.frameOf(panel(app))
        for output in outputs {
          let card = app.frameOf(app.card(output.id))
          let buttonView = try XCTUnwrap(toggle(app, output.id))
          let button = app.frameOf(buttonView)
          XCTAssertEqual(panelFrame.union(card), panelFrame, name)
          XCTAssertEqual(card.union(button), card, name)
          let center = NSPoint(x: button.midX, y: button.midY)
          let hit = app.window.contentView?.superview?.hitTest(center)
          XCTAssertTrue(hit.map { $0 === buttonView || $0.isDescendant(of: buttonView) } ?? false, name)
        }
      }
    }
  }

  func test027CA25OneWideCardHasItsPreviewAtTheLeft() throws {
    let app = try openOutputCards([television])

    let stage = app.frameOf(app.identified("output-stage-tv"))
    let button = app.frameOf(toggle(app, "tv"))

    XCTAssertLessThan(stage.maxX, button.minX)
    XCTAssertEqual(stage.width / stage.height, 16 / 9, accuracy: 0.02)
  }

  func test027CA26TheScrollbarIsAlwaysThereAndCoversNothing() throws {
    let app = try openOutputCards([television, screenMonitor, projector])

    XCTAssertGreaterThan(maxScrollExtent(app), 0)
    let bar = try XCTUnwrap(scroll(app))
    XCTAssertTrue(bar.hasVerticalScroller)
    XCTAssertFalse(bar.autohidesScrollers)
    XCTAssertEqual(bar.scrollerStyle, .legacy)
    let card = app.frameOf(app.card("monitor"))
    XCTAssertGreaterThanOrEqual(app.frameOf(bar).maxX - card.maxX, 12)
  }
}
