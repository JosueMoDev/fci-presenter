import AppKit
import Core
import XCTest

@testable import Presenter

private let operatorMonitor = Output(id: "operator", name: "Monitor del operador", width: 2560, height: 1600, hasOperator: true)
private let projector = Output(id: "projector", name: "Proyector", width: 1920, height: 1080)
private let failure = "No se pudo cambiar la salida. Intenta de nuevo."

private func screens(_ count: Int) -> [Output] {
  count < 1 ? [] : (1...count).map { Output(id: "\($0)", name: "Pantalla \($0)", width: 1920, height: 1080) }
}

final class OutputsPanelTests: XCTestCase {
  private let controls = ["Limpiar", "Solo fondo", "Anterior", "Siguiente"]

  private func panel(_ app: OperatorHarness) -> LivePanelView? { app.views(LivePanelView.self).first }

  private func inPanel(_ app: OperatorHarness, _ label: String) -> NSView? { OperatorHarness.view(labeled: label, in: panel(app)) }

  private func panelHas(_ app: OperatorHarness, _ text: String) -> Bool { OperatorHarness.texts(in: panel(app)).contains(text) }

  private func cards(_ app: OperatorHarness, _ outputs: [Output]) -> [NSRect] { outputs.map { app.frameOf(app.card($0.id)) } }

  private func isHittable(_ app: OperatorHarness, _ view: NSView?) -> Bool {
    guard let view = view else { return false }
    let frame = app.frameOf(view)
    let hit = app.window.contentView?.superview?.hitTest(NSPoint(x: frame.midX, y: frame.midY))
    return hit.map { $0 === view || $0.isDescendant(of: view) } ?? false
  }

  func test027CA01TheOutputsHaveNoTab() throws {
    let app = try openOutputCards([projector])

    XCTAssertEqual(LibrarySection.allCases.map { $0.label }, ["Música", "Biblia", "Mi servicio", "Ajustes"])
    XCTAssertFalse(app.contains("Pantallas"))
  }

  func test027CA02EveryTabHasTheCardsWithNothingAbove() throws {
    let app = try openOutputCards([operatorMonitor, projector])

    for section in LibrarySection.allCases {
      app.openSection(section)
      XCTAssertNotNil(OperatorHarness.identified("output-card-operator", in: panel(app)), "\(section)")
      XCTAssertNotNil(OperatorHarness.identified("output-card-projector", in: panel(app)), "\(section)")
      let top = app.frameOf(app.card("projector")).maxY
      for label in OperatorHarness.views(NSTextField.self, in: panel(app)) where !label.stringValue.isEmpty {
        XCTAssertLessThanOrEqual(app.frameOf(label).maxY, top + 0.5, "\(section) \(label.stringValue)")
      }
    }
  }

  func test027CA09CardsShareARowInEachWindow() throws {
    for (window, perRow) in [
      (NSSize(width: 1280, height: 800), 2), (NSSize(width: 1440, height: 900), 2), (NSSize(width: 1920, height: 1080), 3),
      (NSSize(width: 2560, height: 1440), 4),
    ] {
      let outputs = screens(5)
      let app = try openOutputCards(outputs, window: window)
      let found = cards(app, outputs)
      let name = "\(window)"

      XCTAssertEqual(found.filter { abs($0.maxY - found[0].maxY) < 0.5 }.count, perRow, name)
      XCTAssertEqual(found[1].minX - found[0].maxX, 12, accuracy: 0.5, name)
      XCTAssertEqual(found[0].minY - found[perRow].maxY, 12, accuracy: 0.5, name)
      for (index, output) in outputs.enumerated() {
        XCTAssertGreaterThanOrEqual(found[index].width, 260, name)
        for label in ["Proyectar", "Aa"] {
          let button = app.frameOf(OperatorHarness.views(NSButton.self, in: app.card(output.id)).first { $0.title == label })
          XCTAssertEqual(found[index].union(button), found[index], "\(name) \(label)")
        }
      }
    }
  }

  func test027CA10FewerOutputsShareTheWholeWidth() throws {
    let displays = FakeDisplayGateway([])
    let app = try openPanel(displays: displays)
    app.tapLine(1)
    app.resize(NSSize(width: 2560, height: 1440))
    displays.connect(screens(4))
    app.settle()
    let four = cards(app, screens(4))

    for count in stride(from: 3, to: 0, by: -1) {
      displays.connect(screens(count))
      app.settle()
      let found = cards(app, screens(count))
      XCTAssertEqual(Set(found.map { $0.maxY }).count, 1, "\(count)")
      XCTAssertEqual(found[0].minX, four[0].minX, accuracy: 0.5, "\(count)")
      XCTAssertEqual(found[found.count - 1].maxX, four[3].maxX, accuracy: 0.5, "\(count)")
    }
  }

  func test027CA11TheControlsStayInViewWithManyOutputs() throws {
    let app = try openOutputCards(screens(8))
    let before = controls.map { app.frameOf(inPanel(app, $0)) }
    let last = try XCTUnwrap(app.inCard("8", "Proyectar"))

    last.scrollToVisible(last.bounds)
    app.settle()

    XCTAssertTrue(isHittable(app, last))
    for (index, control) in controls.enumerated() {
      XCTAssertTrue(isHittable(app, inPanel(app, control)), control)
      XCTAssertEqual(app.frameOf(inPanel(app, control)), before[index], control)
    }
  }

  func test027CA14ANewOutputWaitsAndALostOneStopsNobody() throws {
    let displays = FakeDisplayGateway([])
    let app = try openPanel(displays: displays)
    app.tapLine(1)
    displays.connect([projector])
    app.settle()
    app.pressInCard("projector", "Proyectar")
    let live = app.projection

    displays.connect([projector] + screens(1))
    app.settle()
    XCTAssertTrue(app.cardHas("1", "Sin proyectar"))
    XCTAssertEqual(displays.calls, ["open projector"])
    app.pressInCard("1", "Proyectar")
    displays.connect(screens(1))
    app.settle()

    XCTAssertNil(app.card("projector"))
    XCTAssertTrue(app.cardHas("1", "Proyectando"))
    XCTAssertEqual(app.projection, live)
    displays.connect([projector] + screens(1))
    app.settle()
    XCTAssertTrue(app.cardHas("projector", "Proyectando"))
    XCTAssertEqual(app.projection, live)
  }

  func test027CA15TheSummarySaysIfItIsLiveOrReady() throws {
    let app = try openOutputCards([projector])

    XCTAssertTrue(panelHas(app, "Preparado: Doce"))
    app.pressInCard("projector", "Proyectar")
    XCTAssertTrue(panelHas(app, "En vivo: Doce"))
    app.tap(inPanel(app, "Limpiar"))
    XCTAssertTrue(panelHas(app, "Nada en vivo"))
  }

  func test027CA16WithoutOutputsTheServiceCanBePrepared() throws {
    let app = try openOutputCards([])

    XCTAssertTrue(panelHas(app, "No hay pantallas conectadas"))
    XCTAssertTrue(panelHas(app, "Conecta la TV por cable o por AirPlay y aparecerá aquí sola."))
    XCTAssertTrue(OperatorHarness.views(LiveOutputView.self, in: panel(app)).filter { !$0.isHiddenOrHasHiddenAncestor }.isEmpty)
    XCTAssertTrue(panelHas(app, "Preparado: Doce"))
    app.openSection(.service)
    XCTAssertTrue(isHittable(app, app.identified("service-next")))
  }

  func test027CA18AFailureIsToldInThePanel() throws {
    let displays = FakeDisplayGateway([])
    let app = try openPanel(displays: displays)
    app.tapLine(1)
    displays.connect([projector])
    app.settle()

    displays.succeeds = false
    app.pressInCard("projector", "Proyectar")
    XCTAssertTrue(isHittable(app, OperatorHarness.views(AppLabel.self, in: panel(app)).first { $0.stringValue == failure }))
    displays.succeeds = true
    app.pressInCard("projector", "Proyectar")

    XCTAssertFalse(app.contains(failure))
    XCTAssertTrue(app.cardHas("projector", "Proyectando"))
  }

  func test027CA19TheScreenReaderHearsEachChange() throws {
    let app = try openOutputCards([])
    var before = app.context.outputs.state
    var heard: [String] = []
    let subscription = app.context.outputs.store.observeChanges { state in
      heard += outputChanges(before, state)
      before = state
    }
    defer { subscription.cancel() }
    let take = { () -> [String] in
      defer { heard = [] }
      return heard
    }

    app.displays.connect([projector])
    app.settle()
    XCTAssertEqual(take(), ["Proyector, conectada"])
    app.pressInCard("projector", "Proyectar")
    XCTAssertEqual(take(), ["Proyector, proyectando"])
    app.pressInCard("projector", "Dejar de proyectar")
    XCTAssertEqual(take(), ["Proyector, sin proyectar"])
    app.displays.connect([])
    app.settle()
    XCTAssertEqual(take(), ["Proyector, desconectada"])
  }

  func testTheKeyboardStillWorksAfterOpeningAnOutput() throws {
    let app = try openOutputCards([projector])

    app.pressInCard("projector", "Proyectar")
    app.press(Key.down)

    XCTAssertEqual(app.liveText, "Doce, texto 2")
  }

  func test027CA22BothSidesShareWhatIsLeft() throws {
    for width in [1280, 1440, 1920, 2560] as [CGFloat] {
      let app = try openOutputCards([projector], window: NSSize(width: width, height: 900))
      let panelFrame = app.frameOf(panel(app))
      let content = app.frameOf(app.views(SectionPanel.self).first)

      XCTAssertGreaterThanOrEqual(panelFrame.width, 560, "\(width)")
      XCTAssertEqual(content.width - panelFrame.width, 60, accuracy: 1, "\(width)")
      XCTAssertGreaterThan(content.minX, panelFrame.maxX, "\(width)")
    }
  }

  func test027CA22ThePanelGoesAboveTheContentInNarrowWindows() throws {
    for window in [NSSize(width: 1100, height: 800), NSSize(width: 800, height: 700)] {
      let app = try openOutputCards([operatorMonitor, projector], window: window)
      let panelFrame = app.frameOf(panel(app))
      let content = app.frameOf(app.views(SectionPanel.self).first)

      XCTAssertLessThanOrEqual(content.maxY, panelFrame.minY + 0.5, "\(window)")
      XCTAssertGreaterThanOrEqual(content.minY, -0.5, "\(window)")
      for control in controls { XCTAssertTrue(isHittable(app, inPanel(app, control)), "\(window) \(control)") }
      app.pressInCard("projector", "Proyectar")
      XCTAssertTrue(app.cardHas("projector", "Proyectando"), "\(window)")
    }
  }
}
