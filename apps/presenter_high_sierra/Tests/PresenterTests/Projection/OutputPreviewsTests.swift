import AppKit
import Core
import XCTest

@testable import Presenter

private let outputs = [
  Output(id: "1", name: "Proyector", width: 1024, height: 768), Output(id: "2", name: "Monitor del coro", width: 1920, height: 1080),
  Output(id: "3", name: "Pantalla ancha", width: 2560, height: 1080),
]

final class OutputPreviewsTests: XCTestCase {
  private func fontSize(_ pieces: [TextPiece]) -> CGFloat {
    guard let text = pieces.first?.text, text.length > 0 else { return 0 }
    return (text.attribute(.font, at: 0, effectiveRange: nil) as? NSFont)?.pointSize ?? 0
  }

  func test027CA04AnyProportionIsWholeBetweenBlackBars() throws {
    let app = try openOutputCards(outputs)

    for output in outputs {
      let stageView = try XCTUnwrap(app.identified("output-stage-\(output.id)"))
      let stage = app.frameOf(stageView)
      let view = app.frameOf(app.drawing(output.id))
      XCTAssertEqual(view.width / view.height, CGFloat(output.width) / CGFloat(output.height), accuracy: 0.02, output.name)
      XCTAssertEqual(stage.union(view), stage, output.name)
      XCTAssertEqual(view.midX, stage.midX, accuracy: 0.5, output.name)
      XCTAssertEqual(view.midY, stage.midY, accuracy: 0.5, output.name)
      let fills = [view.width / stage.width, view.height / stage.height].contains { abs($0 - 1) <= 0.01 }
      XCTAssertTrue(fills, output.name)
      let behind = stageView.layer?.backgroundColor.flatMap { NSColor(cgColor: $0)?.usingColorSpace(.sRGB) }
      XCTAssertEqual(behind.map { [$0.redComponent, $0.greenComponent, $0.blueComponent, $0.alphaComponent] }, [0, 0, 0, 1], output.name)
    }
  }

  func test027CA12AllPreviewsShowTheSame() throws {
    let app = try openOutputCards(outputs)
    app.pressInCard("1", "Proyectar")
    let expectSame = { (text: String, mode: ProjectionMode) in
      for output in outputs {
        let state = app.drawing(output.id)?.canvas.scene?.state
        XCTAssertEqual(state?.liveFragment?.text, text, output.name)
        XCTAssertEqual(state?.mode, mode, output.name)
      }
    }

    expectSame("Doce, texto 1", .normal)
    app.press(Key.down)
    expectSame("Doce, texto 2", .normal)
    app.pressHideText()
    expectSame("Doce, texto 2", .textHidden)
  }

  func test027CA12APreviewIsComposedLikeItsOutput() throws {
    let app = try openOutputCards(outputs)
    let view = try XCTUnwrap(app.drawing("2"))
    let fragment = try XCTUnwrap(app.projection.liveFragment)
    let theme = app.context.settings.state.theme

    let preview = OutputTextLayer.layout(fragment, theme: theme, textSize: .normal, screen: view.bounds.size)
    let output = OutputTextLayer.layout(fragment, theme: theme, textSize: .normal, screen: CGSize(width: 1920, height: 1080))

    let previewRatio = fontSize(preview) / view.bounds.height
    let outputRatio = fontSize(output) / 1080
    XCTAssertEqual(previewRatio, outputRatio, accuracy: outputRatio * 0.03)
  }
}
