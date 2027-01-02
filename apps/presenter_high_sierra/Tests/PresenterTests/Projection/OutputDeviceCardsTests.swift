import AppKit
import Core
import XCTest

@testable import Presenter

private let asusMonitor = Output(id: "monitor", name: "PA278QV", width: 2560, height: 1440, brand: "ASUS", connection: .cable)
private let sidecarTablet = Output(
  id: "tablet", name: "Sidecar Display", width: 2138, height: 1332, connection: .sidecar, device: .tablet)
private let television = Output(id: "tv", name: "Samsung 6 Series (55)", width: 1920, height: 1080, connection: .airPlay)
private let unknown = Output(id: "unknown", name: "Proyector", width: 1920, height: 1080)

final class OutputDeviceCardsTests: XCTestCase {
  private func has(_ app: OperatorHarness, _ id: String, _ text: String) -> Bool {
    OperatorHarness.texts(in: app.card(id)).contains(text)
  }

  func test027CA07EachCardHasItsResolutionAndItsConnection() throws {
    let app = try openOutputCards([asusMonitor, sidecarTablet, television, unknown])
    var icons: Set<String> = []

    for (id, resolution, connection) in [
      ("monitor", "2560 × 1440 px", "Cable"), ("tablet", "2138 × 1332 px", "Sidecar"), ("tv", "1920 × 1080 px", "AirPlay"),
    ] {
      XCTAssertTrue(has(app, id, resolution), id)
      XCTAssertTrue(has(app, id, "Conexión"), id)
      XCTAssertTrue(has(app, id, connection), id)
      let label = try XCTUnwrap(OperatorHarness.views(AppLabel.self, in: app.card(id)).first { $0.stringValue == connection })
      let icon = OperatorHarness.views(IconView.self, in: label.superview).first?.icon
      icons.insert(try XCTUnwrap(icon.map { "\($0)" }, id))
    }

    XCTAssertEqual(icons.count, 3)
    XCTAssertTrue(has(app, "unknown", "1920 × 1080 px"))
    XCTAssertFalse(has(app, "unknown", "Conexión"))
  }

  func test027CA07TheBrandIsInTheHintOfTheName() throws {
    let app = try openOutputCards([asusMonitor, unknown])

    XCTAssertNotNil(app.inCard("monitor", "PA278QV · ASUS"))
    XCTAssertFalse(has(app, "monitor", "ASUS"))
    let unknownSize = try XCTUnwrap(app.card("unknown")?.frame.size)
    let monitorSize = try XCTUnwrap(app.card("monitor")?.frame.size)
    XCTAssertEqual(unknownSize.width, monitorSize.width, accuracy: 1)
    XCTAssertEqual(unknownSize.height, monitorSize.height, accuracy: 1)
  }

  func test027CA08EachDeviceHasItsIcon() throws {
    let app = try openOutputCards([asusMonitor, sidecarTablet, television, unknown])
    var icons: Set<String> = []

    for (id, device) in [("monitor", "monitor"), ("tablet", "tablet"), ("tv", "television"), ("unknown", "monitor")] {
      let view = OperatorHarness.identified("output-device-\(device)", in: app.card(id))
      XCTAssertNotNil(view, id)
      let icon = OperatorHarness.views(IconView.self, in: view).first?.icon
      icons.insert(try XCTUnwrap(icon.map { "\($0)" }, id))
    }

    XCTAssertEqual(icons.count, 3)
  }
}
