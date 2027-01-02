import AppKit
import Core
import Display
import Infrastructure
import Presenter

final class AppDelegate: NSObject, NSApplicationDelegate {
  private var storage: LibraryStorage?
  private var gateway: WindowDisplayGateway?
  private var context: AppContext?
  private var keeper: SessionKeeper?
  private var startup: StartupController?
  private var operatorWindow: OperatorWindow?
  private var helpAction: MenuAction?
  private var isTerminating = false

  func applicationDidFinishLaunching(_ notification: Notification) {
    let copy = LibraryPlace.prepare()
    let storage = LibraryStorage.inFile(LibraryPlace.own)
    self.storage = storage
    let gateway = WindowDisplayGateway(operatorWindow: nil) { [weak self] outputId in self?.outputContent(outputId) ?? NSView() }
    self.gateway = gateway
    let locations = NativeLocationAccess()
    let resources = Bundle.main.resourceURL ?? URL(fileURLWithPath: Bundle.main.bundlePath)
    let ports = AppPorts(
      songs: storage.songs, announcements: storage.announcements, servicePlan: storage.servicePlan, settings: storage.settings,
      session: storage.session, bibles: LocalBibleProvider(FolderBibleFiles(resources.appendingPathComponent("bibles"))),
      locations: locations, assets: LocalAssetStore(locations), pdfReader: PDFKitReader(), displays: gateway,
      alarm: SoundAlarm(sound: resources.appendingPathComponent("sounds/buzzer.wav")))
    let context = AppContext(ports: ports)
    self.context = context
    let keeper = SessionKeeper(context: context)
    self.keeper = keeper
    let startup = StartupController(context: context, keeper: keeper)
    self.startup = startup
    context.settings.ready.onValue { [weak self] _ in self?.open(copy) }
  }

  private func open(_ copy: LibraryCopyResult) {
    guard let context = context, let startup = startup, let keeper = keeper else { return }
    let window = OperatorWindow(context: context, startup: startup, closeGuard: CloseGuard(context: context, keeper: keeper))
    operatorWindow = window
    gateway?.attach(operatorWindow: window)
    let (menu, help) = AppMenu.make { [weak window, weak context] in
      guard let window = window, let context = context else { return }
      window.showKeyboardHelp(context.workspace.state.section)
    }
    helpAction = help
    NSApp.mainMenu = menu
    window.onClosed = { NSApp.terminate(nil) }
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    startup.start()
    if copy == .failed {
      window.notify("No se pudo copiar la biblioteca de la otra versión. La app empieza vacía.")
    }
  }

  private func outputContent(_ outputId: String) -> NSView {
    guard let context = context else { return NSView() }
    return LiveOutputView(context: context, outputId: outputId, isPreview: false)
  }

  func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
    guard let window = operatorWindow, window.isVisible, !window.isConfirmedClosing else { return .terminateNow }
    window.confirmClose().onValue { canClose in sender.reply(toApplicationShouldTerminate: canClose) }
    return .terminateLater
  }

  func applicationWillTerminate(_ notification: Notification) {
    guard !isTerminating else { return }
    isTerminating = true
    gateway?.closeAll()
    _ = storage?.close()
  }
}
