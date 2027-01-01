import Cocoa
import FlutterMacOS
import desktop_drop
import multiview_desktop

class MainFlutterWindow: NSWindow {
  private var outputPlacer: OutputPlacer?
  private var folderAccess: FolderAccess?
  private(set) var hasClosed = false

  override func awakeFromNib() {
    let engine = FlutterEngine(
      name: "main_flutter_engine", project: nil, allowHeadlessExecution: true)
    MultiviewDesktopPlugin.prepareEngine(engine, window: self)

    let flutterViewController = FlutterViewController(engine: engine, nibName: nil, bundle: nil)
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: false)

    RegisterGeneratedPlugins(registry: flutterViewController)
    DesktopDropPlugin.register(
      with: OperatorRegistrar(plugin: "OperatorFileDrop", controller: flutterViewController))
    outputPlacer = OutputPlacer(messenger: engine.binaryMessenger, operatorWindow: self)
    folderAccess = FolderAccess(messenger: engine.binaryMessenger)

    standardWindowButton(.closeButton)?.target = self
    standardWindowButton(.closeButton)?.action = #selector(quit)

    super.awakeFromNib()
  }

  override func performClose(_ sender: Any?) {
    quit()
  }

  override func close() {
    hasClosed = true
    outputPlacer?.closeOutputs()
    super.close()
    DispatchQueue.main.async { NSApp.terminate(nil) }
  }

  @objc private func quit() {
    NSApp.terminate(self)
  }
}
