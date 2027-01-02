import AppKit
import Core

public final class WindowDisplayGateway: DisplayGateway {
  public private(set) lazy var outputs = Feed<[Output]> { [weak self] _ in
    DispatchQueue.main.async { self?.publish() }
  }

  private let makeContent: (String) -> NSView
  private weak var operatorWindow: NSWindow?
  private var windows: [String: OutputWindow] = [:]
  private var screenChanges: NSObjectProtocol?

  public init(operatorWindow: NSWindow?, makeContent: @escaping (String) -> NSView) {
    self.operatorWindow = operatorWindow
    self.makeContent = makeContent
    screenChanges = NotificationCenter.default.addObserver(
      forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
    ) { [weak self] _ in self?.screensChanged() }
  }

  deinit {
    if let observer = screenChanges { NotificationCenter.default.removeObserver(observer) }
  }

  public func attach(operatorWindow: NSWindow) {
    self.operatorWindow = operatorWindow
    publish()
  }

  public func open(_ outputId: String) -> Deferred<Bool> {
    if windows[outputId] != nil { return .value(true) }
    let focused = operatorWindow?.firstResponder
    let window = OutputWindow(content: makeContent(outputId))
    windows[outputId] = window
    place(window, outputId)
    if let operatorWindow = operatorWindow, operatorWindow.isVisible {
      operatorWindow.makeKey()
      if let focused = focused { operatorWindow.makeFirstResponder(focused) }
    }
    return .value(true)
  }

  public func close(_ outputId: String) -> Deferred<Bool> {
    windows.removeValue(forKey: outputId)?.discard()
    return .value(true)
  }

  public func closeAll() {
    let open = Array(windows.values)
    windows.removeAll()
    open.forEach { $0.discard() }
  }

  private func screensChanged() {
    for (outputId, window) in windows { place(window, outputId) }
    publish()
  }

  private func place(_ window: OutputWindow, _ outputId: String) {
    guard let screen = ScreenCatalog.screen(withId: outputId) else {
      window.orderOut(nil)
      return
    }
    if screen == operatorWindow?.screen {
      window.placeAsPreview(on: screen, below: operatorWindow)
    } else {
      window.placeFullScreen(on: screen)
    }
  }

  private func publish() {
    outputs.send(ScreenCatalog.externalOutputs(operatorScreen: operatorWindow?.screen))
  }
}
