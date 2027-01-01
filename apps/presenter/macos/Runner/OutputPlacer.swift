import Cocoa
import FlutterMacOS

final class OutputPlacer {
  private struct Output {
    let window: NSWindow
    let displayId: String
  }

  private let channel: FlutterMethodChannel
  private weak var operatorWindow: NSWindow?
  private var outputs: [Int64: Output] = [:]

  init(messenger: FlutterBinaryMessenger, operatorWindow: NSWindow) {
    self.operatorWindow = operatorWindow
    channel = FlutterMethodChannel(name: "display/outputs", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(screensChanged),
      name: NSApplication.didChangeScreenParametersNotification,
      object: nil
    )
  }

  func closeOutputs() {
    let windows = outputs.values.map(\.window)
    outputs.removeAll()
    windows.forEach(destroy)
  }

  private func destroy(_ window: NSWindow) {
    window.orderOut(nil)
    window.close()
  }

  private func handle(_ call: FlutterMethodCall, result: FlutterResult) {
    let arguments = call.arguments as? [String: Any]
    switch call.method {
    case "displays":
      result(describeScreens())
    case "present":
      guard let viewId = (arguments?["viewId"] as? NSNumber)?.int64Value,
        let displayId = arguments?["displayId"] as? String,
        let window = findWindow(viewId)
      else {
        result(FlutterError(code: "NO_WINDOW", message: "Output window not found", details: nil))
        return
      }
      let output = Output(window: window, displayId: displayId)
      outputs[viewId] = output
      place(output)
      result(nil)
    case "forget":
      if let viewId = (arguments?["viewId"] as? NSNumber)?.int64Value,
        let output = outputs.removeValue(forKey: viewId)
      {
        output.window.orderOut(nil)
        output.window.styleMask = [.titled, .closable]
      }
      result(nil)
    case "destroy":
      if let viewId = (arguments?["viewId"] as? NSNumber)?.int64Value {
        outputs.removeValue(forKey: viewId)
        if let window = findWindow(viewId), window !== operatorWindow { destroy(window) }
      }
      result(nil)
    case "reset":
      closeOutputs()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  @objc private func screensChanged() {
    outputs.values.forEach(place)
    channel.invokeMethod("displaysChanged", arguments: describeScreens())
  }

  private func findWindow(_ viewId: Int64) -> NSWindow? {
    NSApp.windows.first {
      ($0.contentViewController as? FlutterViewController)?.viewIdentifier == viewId
    }
  }

  private func place(_ output: Output) {
    guard let screen = NSScreen.screens.first(where: { identifier($0) == output.displayId }) else {
      output.window.orderOut(nil)
      return
    }
    if screen == operatorWindow?.screen {
      placeAsPreview(output.window, on: screen)
    } else {
      placeFullScreen(output.window, on: screen)
    }
  }

  private func placeFullScreen(_ window: NSWindow, on screen: NSScreen) {
    window.styleMask = .borderless
    window.hasShadow = false
    window.level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 1)
    window.collectionBehavior = [
      .canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary,
    ]
    window.setFrame(screen.frame, display: true)
    window.orderFrontRegardless()
  }

  private func placeAsPreview(_ window: NSWindow, on screen: NSScreen) {
    window.styleMask = [.titled, .resizable]
    window.level = .normal
    window.collectionBehavior = []
    let area = screen.visibleFrame
    let size = NSSize(width: 480, height: 298)
    let origin = NSPoint(x: area.maxX - size.width, y: area.minY)
    window.setFrame(NSRect(origin: origin, size: size), display: true)
    if let operatorWindow = operatorWindow {
      window.order(.below, relativeTo: operatorWindow.windowNumber)
    }
  }

  private func describeScreens() -> [[String: Any]] {
    NSScreen.screens.map { screen in
      [
        "id": identifier(screen),
        "name": screen.localizedName,
        "width": Int(screen.frame.width * screen.backingScaleFactor),
        "height": Int(screen.frame.height * screen.backingScaleFactor),
        "hasOperator": screen == operatorWindow?.screen,
        "isBuiltIn": CGDisplayIsBuiltin(displayNumber(screen)) != 0,
        "vendor": Int(CGDisplayVendorNumber(displayNumber(screen))),
        "isTablet": isSidecar(screen),
        "connection": connection(screen) ?? "",
      ]
    }
  }

  private func isSidecar(_ screen: NSScreen) -> Bool {
    screen.localizedName.contains("Sidecar")
  }

  private func connection(_ screen: NSScreen) -> String? {
    if isSidecar(screen) { return "sidecar" }
    if WiredDisplays.contains(displayNumber(screen)) { return "cable" }
    if screen.localizedName.contains("AirPlay") { return "airPlay" }
    return nil
  }

  private func displayNumber(_ screen: NSScreen) -> CGDirectDisplayID {
    let key = NSDeviceDescriptionKey("NSScreenNumber")
    return (screen.deviceDescription[key] as? NSNumber)?.uint32Value ?? 0
  }

  private func identifier(_ screen: NSScreen) -> String {
    let number = displayNumber(screen)
    guard let uuid = CGDisplayCreateUUIDFromDisplayID(number)?.takeRetainedValue() else {
      return String(number)
    }
    return CFUUIDCreateString(nil, uuid) as String
  }
}
