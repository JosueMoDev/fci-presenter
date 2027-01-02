import AppKit
import Core
import XCTest

@testable import Display

private func details(
  _ id: String = "a", name: String? = "Pantalla", isBuiltIn: Bool = false, vendor: Int = 0, isWired: Bool = false
) -> ScreenDetails {
  ScreenDetails(
    id: id, number: 7, registryName: name, width: 1920, height: 1080, isBuiltIn: isBuiltIn, hasOperator: isBuiltIn, vendor: vendor,
    isWired: isWired)
}

final class OutputDeviceTests: XCTestCase {
  func testCA05TheVendorCodeOfEachBrandGivesItsName() {
    let brands = [
      (0x6B3, "ASUS"), (0x610, "Apple"), (0x10AC, "Dell"), (0x1E6D, "LG"), (0x4C2D, "Samsung"), (0x4CA3, "Epson"), (0x9D1, "BenQ"),
    ]
    for (vendor, brand) in brands { XCTAssertEqual(details(vendor: vendor).output?.brand, brand, brand) }
  }

  func testCA05AnUnknownVendorHasNoBrand() {
    XCTAssertNil(details(vendor: 1).output?.brand)
  }

  func testCA06ReadsTheConnectionOnlyWhenItIsKnown() {
    XCTAssertEqual(details(name: "iPad Sidecar").output?.connection, .sidecar)
    XCTAssertEqual(details(isWired: true).output?.connection, .cable)
    XCTAssertEqual(details(name: "AirPlay TV").output?.connection, .airPlay)
    XCTAssertNil(details().output?.connection)
  }

  func testCA09OnlyATabletIsReadAsATablet() {
    XCTAssertEqual(details(name: "iPad Sidecar").output?.device, .tablet)
    XCTAssertEqual(details(name: "Proyector").output?.device, .monitor)
  }

  func testCA11AnOutputWithoutDetailsCanStillBeUsed() throws {
    let output = try XCTUnwrap(details(name: nil).output)

    XCTAssertEqual(output.id, "a")
    XCTAssertEqual(output.name, "Pantalla 7")
    XCTAssertNil(output.brand)
    XCTAssertEqual(output.device, .monitor)
  }

  func testReadsTheOutputsSentByTheSystem() {
    XCTAssertEqual(details(name: "Proyector").output, Output(id: "a", name: "Proyector", width: 1920, height: 1080))
  }

  func testLeavesOutTheBuiltInDisplayOfALaptop() {
    let outputs = [details("integrada", isBuiltIn: true), details("proyector")].compactMap { $0.output }

    XCTAssertEqual(outputs.map { $0.id }, ["proyector"])
  }
}

final class NativeLocationAccessTests: XCTestCase {
  func testCA01TheDefaultLocationIsInsideTheHomeFolder() throws {
    let location = try awaited(NativeLocationAccess().open(nil))

    XCTAssertEqual(location?.folder, "\(NSHomeDirectory())/dev/fci/assets")
  }

  func testCA05OpensAChosenLocationAsItIs() throws {
    let usb = AssetLocation(path: "/usb", permission: "abc")

    XCTAssertEqual(try awaited(NativeLocationAccess().open(usb)), usb)
  }
}

final class OperatorFocusTests: XCTestCase {
  func test001CA07ThePanelKeepsTheKeyboard() {
    let window = OutputWindow(content: NSView())

    XCTAssertFalse(window.canBecomeKey)
    XCTAssertFalse(window.canBecomeMain)
    window.discard()
  }
}

final class WindowDisplayGatewayTests: XCTestCase {
  func testClosingAnOutputThatIsNotOpenSucceeds() throws {
    let gateway = WindowDisplayGateway(operatorWindow: nil) { _ in NSView() }

    XCTAssertTrue(try awaited(gateway.close("a")))
  }

  func testPublishesTheConnectedOutputs() throws {
    let gateway = WindowDisplayGateway(operatorWindow: nil) { _ in NSView() }

    let outputs = try first(gateway.outputs)

    XCTAssertEqual(Set(outputs.map { $0.id }).count, outputs.count)
    XCTAssertLessThanOrEqual(outputs.count, NSScreen.screens.count)
  }
}
