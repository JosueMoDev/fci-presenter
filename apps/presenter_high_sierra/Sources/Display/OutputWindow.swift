import AppKit

final class OutputWindow: NSWindow {
  static let previewSize = NSSize(width: 480, height: 298)

  init(content: NSView) {
    super.init(contentRect: NSRect(origin: .zero, size: OutputWindow.previewSize), styleMask: [.titled], backing: .buffered, defer: false)
    title = "Salida"
    backgroundColor = .black
    isReleasedWhenClosed = false
    animationBehavior = .none
    contentView = content
  }

  override var canBecomeKey: Bool { false }

  override var canBecomeMain: Bool { false }

  func placeFullScreen(on screen: NSScreen) {
    styleMask = .borderless
    hasShadow = false
    level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 1)
    collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
    setFrame(screen.frame, display: true)
    orderFrontRegardless()
  }

  func placeAsPreview(on screen: NSScreen, below operatorWindow: NSWindow?) {
    styleMask = [.titled, .resizable]
    title = "Salida"
    hasShadow = true
    level = .normal
    collectionBehavior = []
    let area = screen.visibleFrame
    let size = OutputWindow.previewSize
    setFrame(NSRect(origin: NSPoint(x: area.maxX - size.width, y: area.minY), size: size), display: true)
    if let operatorWindow = operatorWindow {
      order(.below, relativeTo: operatorWindow.windowNumber)
    } else {
      orderFront(nil)
    }
  }

  func discard() {
    orderOut(nil)
    contentView = nil
    close()
  }
}
