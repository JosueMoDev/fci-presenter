import AppKit
import Core
import XCTest

@testable import Presenter

private let tolerance: CGFloat = 2
private let television = Output(id: "tv", name: "Samsung 6 Series (55)", width: 1920, height: 1080, connection: .airPlay)
private let screenMonitor = Output(id: "monitor", name: "PA278QV", width: 2560, height: 1440)
private let operatorMonitor = Output(id: "operator", name: "Monitor del operador", width: 1920, height: 1080, hasOperator: true)
private let longName = Output(id: "long", name: "Proyector principal del auditorio grande de la planta baja", width: 1920, height: 1080)

final class OutputCardsTests: XCTestCase {
  private func border(_ app: OperatorHarness, _ id: String) -> NSColor? {
    (app.identified("output-frame-\(id)") as? BoxView)?.look(app.window.palette).border
  }

  private func buttons(_ app: OperatorHarness, _ id: String) -> [NSButton] {
    OperatorHarness.views(NSButton.self, in: app.card(id)).filter { !$0.isHiddenOrHasHiddenAncestor }
  }

  func test027CA03ThePreviewFillsTheWidthOfItsCard() throws {
    let app = try openOutputCards([television, screenMonitor], window: NSSize(width: 1280, height: 1000))

    for id in ["tv", "monitor"] {
      let card = app.frameOf(app.card(id))
      let stage = app.frameOf(app.identified("output-stage-\(id)"))
      XCTAssertEqual(stage.width, card.width, accuracy: tolerance * 2, id)
      XCTAssertEqual(stage.maxY, card.maxY, accuracy: tolerance, id)
      XCTAssertEqual(stage.width / stage.height, 16 / 9, accuracy: 0.02, id)
    }
  }

  func test027CA05TheCardTellsIfItsOutputIsOn() throws {
    let app = try openOutputCards([television, screenMonitor])
    let palette = app.window.palette
    XCTAssertNotNil(app.statusLabel("tv", "Sin proyectar"))
    XCTAssertNotNil(app.identified("output-dim-tv"))

    app.pressInCard("tv", "Proyectar")

    XCTAssertNotNil(app.statusLabel("tv", "Proyectando"))
    XCTAssertEqual(border(app, "tv"), palette.accent)
    XCTAssertNil(app.identified("output-dim-tv"))
    XCTAssertNotNil(app.statusLabel("monitor", "Sin proyectar"))
    XCTAssertEqual(border(app, "monitor"), palette.border)
    XCTAssertNotNil(app.identified("output-dim-monitor"))
    XCTAssertNotNil(app.drawing("monitor"))
  }

  func test027CA06NamesAreReadWholeInEveryWindow() throws {
    let windows = [
      NSSize(width: 1280, height: 800), NSSize(width: 1440, height: 900), NSSize(width: 1920, height: 1080), NSSize(width: 2560, height: 1440),
      NSSize(width: 800, height: 700),
    ]
    for window in windows {
      let app = try openOutputCards([television, screenMonitor, longName, operatorMonitor], window: window)
      for output in [television, longName] {
        let name = try XCTUnwrap(OperatorHarness.views(AppLabel.self, in: app.card(output.id)).first { $0.stringValue == output.name })
        let needed = name.cell?.cellSize(forBounds: NSRect(x: 0, y: 0, width: name.bounds.width, height: .greatestFiniteMagnitude))
        XCTAssertLessThanOrEqual(needed?.height ?? .infinity, name.bounds.height + 1, "\(window) \(output.name)")
        XCTAssertLessThanOrEqual(name.intrinsicContentSize.width <= name.bounds.width + 1 || name.maximumNumberOfLines != 1 ? 0 : 1, 0, "\(window) \(output.name)")
        let nameFrame = app.frameOf(name)
        XCTAssertLessThanOrEqual(app.frameOf(app.identified("output-status-\(output.id)")).maxY, nameFrame.minY + 0.5, "\(window)")
        let card = app.frameOf(app.card(output.id))
        XCTAssertEqual(card.union(nameFrame), card, "\(window)")
      }
    }
  }

  func test027CA13TheButtonOnlyChangesItsOwnOutput() throws {
    let displays = FakeDisplayGateway([])
    let app = try openPanel(displays: displays)
    app.tapLine(1)
    displays.connect([television, screenMonitor])
    app.settle()
    let live = app.projection

    app.pressInCard("monitor", "Proyectar")
    app.pressInCard("tv", "Proyectar")
    app.pressInCard("monitor", "Dejar de proyectar")

    XCTAssertEqual(displays.calls, ["open monitor", "open tv", "close monitor"])
    XCTAssertNotNil(app.statusLabel("tv", "Proyectando"))
    XCTAssertEqual(app.projection, live)
  }

  func test027CA20TheButtonsAreTallAndFollowTheCards() throws {
    let app = try openOutputCards([television, screenMonitor, longName])
    let ids = ["tv", "monitor", "long"]
    for id in ids {
      let found = buttons(app, id)
      XCTAssertEqual(found.count, 2, id)
      for button in found { XCTAssertEqual(button.frame.height, 44, id) }
    }
    let focusedCard: () -> String? = {
      guard let focused = app.window.firstResponder as? NSView else { return nil }
      return ids.first { id in app.card(id).map { focused.isDescendant(of: $0) } ?? false }
    }

    var visited: [String?] = []
    for _ in 0..<60 {
      app.press(Key.tab, "\t")
      visited.append(focusedCard())
    }

    let start = try XCTUnwrap(visited.firstIndex(of: "tv"))
    XCTAssertEqual(Array(visited[start..<min(start + 6, visited.count)]), ids.flatMap { [$0, $0] })
  }

  func test027CA21TheOperatorScreenWarnsAboutItsSmallWindow() throws {
    let app = try openOutputCards([operatorMonitor, screenMonitor])

    XCTAssertEqual((app.inCard("operator", "Proyectar en ventana pequeña") as? NSButton)?.title, "Ventana pequeña")
    XCTAssertEqual(app.inCard("operator", "Proyectar en ventana pequeña")?.toolTip, "Proyectar en ventana pequeña")
    XCTAssertNotNil(app.inCard("monitor", "Proyectar"))
  }

  func test027CA23TheStatusCanBeReadInEachBrightness() throws {
    for palette in [Palette.light, Palette.dark] {
      let app = try openOutputCards([television, screenMonitor])
      app.window.usePalette(palette)
      app.pressInCard("tv", "Proyectar")

      for (id, text) in [("tv", "Proyectando"), ("monitor", "Sin proyectar")] {
        let label = try XCTUnwrap(app.statusLabel(id, text))
        XCTAssertGreaterThan(contrast(label.color(palette), palette.raised), 4.5, text)
      }
    }
  }
}
