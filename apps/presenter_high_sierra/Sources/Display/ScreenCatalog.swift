import AppKit
import Core

enum ScreenCatalog {
  static func identifier(_ screen: NSScreen) -> String {
    let number = displayNumber(screen)
    guard let uuid = CGDisplayCreateUUIDFromDisplayID(number)?.takeRetainedValue() else { return String(number) }
    return CFUUIDCreateString(nil, uuid) as String
  }

  static func screen(withId id: String) -> NSScreen? {
    NSScreen.screens.first { identifier($0) == id }
  }

  static func externalOutputs(operatorScreen: NSScreen?) -> [Output] {
    NSScreen.screens.compactMap { details(of: $0, operatorScreen: operatorScreen).output }
  }

  private static func details(of screen: NSScreen, operatorScreen: NSScreen?) -> ScreenDetails {
    let number = displayNumber(screen)
    let isBuiltIn = CGDisplayIsBuiltin(number) != 0
    return ScreenDetails(
      id: identifier(screen), number: number, registryName: isBuiltIn ? nil : DisplayRegistry.name(of: number),
      width: Int(screen.frame.width * screen.backingScaleFactor), height: Int(screen.frame.height * screen.backingScaleFactor),
      isBuiltIn: isBuiltIn, hasOperator: screen == operatorScreen, vendor: Int(CGDisplayVendorNumber(number)),
      isWired: !isBuiltIn && DisplayRegistry.isWired(number))
  }

  private static func displayNumber(_ screen: NSScreen) -> CGDirectDisplayID {
    (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? 0
  }
}
