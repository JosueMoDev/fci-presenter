import AppKit
import Core

private final class OperatorRoot: FlippedView, PaletteObserver, PaletteRoot {
  override func draw(_ dirtyRect: NSRect) {
    palette.background.setFill()
    bounds.fill()
  }

  func paletteDidChange() { needsDisplay = true }
}

public final class OperatorWindow: PaletteWindow, NSWindowDelegate, Prompts, Dialogs {
  private static let size = NSSize(width: 1280, height: 800)
  private static let heldKeys: Set<UInt16> = [KeyCode.enter, KeyCode.numpadEnter, KeyCode.space]

  public let context: AppContext
  private let startup: StartupController
  private let closeGuard: CloseGuard
  private let systemAppearance = SystemAppearance()
  private let root = OperatorRoot()
  private let toast = ToastView()
  private var operatorScreen: Screen?
  private var projection: ProjectionScreen?
  private var keys: OperatorKeys?
  private var flame: FlameView?
  private var subscriptions: [Subscription] = []
  private var isClosing = false
  private var hadServiceFailure = false
  private var askedVideo: UnplayableVideo?
  public var onClosed: (() -> Void)?

  public init(context: AppContext, startup: StartupController, closeGuard: CloseGuard) {
    self.context = context
    self.startup = startup
    self.closeGuard = closeGuard
    super.init(
      contentRect: NSRect(origin: .zero, size: OperatorWindow.size), styleMask: [.titled, .closable, .miniaturizable, .resizable],
      backing: .buffered, defer: false)
    title = appName
    isReleasedWhenClosed = false
    delegate = self
    contentView = root
    root.addSubview(toast)
    NSLayoutConstraint.activate([
      toast.centerXAnchor.constraint(equalTo: root.centerXAnchor),
      toast.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -Spacing.medium),
      toast.widthAnchor.constraint(lessThanOrEqualTo: root.widthAnchor, constant: -Spacing.medium * 2),
    ])
    context.prompts = self
    usePalette(systemAppearance.palette(for: context.settings.state.appearance))
    systemAppearance.onChange = { [weak self] in self?.refreshPalette() }
    subscriptions.append(context.settings.store.observeChanges { [weak self] _ in self?.refreshPalette() })
    showStartup()
    center()
  }

  private func refreshPalette() {
    usePalette(systemAppearance.palette(for: context.settings.state.appearance))
  }

  private func showStartup() {
    let flame = FlameView(label: appName)
    self.flame = flame
    place(flame)
    flame.flame.onFilled = { [weak self] in self?.openWhenFull() }
    subscriptions.append(
      startup.store.observe { [weak self] state in
        self?.flame?.show(progress: state.progress)
        if state.isOverdue { self?.openLate() }
      })
  }

  private func openWhenFull() {
    if startup.state.isFinished { open() }
  }

  private func openLate() {
    guard projection == nil else { return }
    open()
    DispatchQueue.main.async { [weak self] in self?.notify("La Biblia sigue cargando.") }
  }

  private func open() {
    guard projection == nil else { return }
    flame?.removeFromSuperview()
    flame = nil
    let screen = Screen(context: context, dialogs: self)
    let projection = ProjectionScreen(screen: screen)
    self.operatorScreen = screen
    self.projection = projection
    place(projection)
    let keys = OperatorKeys(
      screen: screen, window: self, searchTarget: { [weak projection] in projection?.sections.searchTarget },
      focusTab: { [weak projection] in projection?.focusCurrentTab() })
    self.keys = keys
    onKeyDown = { [weak self] event in self?.route(event) ?? false }
    onPointerDown = { [weak keys] in keys?.pointerDown() }
    hadServiceFailure = context.servicePlan.state.hasFailed
    subscriptions.append(context.servicePlan.store.observeChanges { [weak self] state in self?.warnAboutService(state.hasFailed) })
    subscriptions.append(context.fileImport.store.observe { [weak self] state in self?.askAbout(state.unplayable.first) })
    subscriptions.append(context.projection.store.observeChanges { [weak context] _ in context?.followLivePoints() })
    subscriptions.append(context.apart.store.observeChanges { [weak context] _ in context?.followLivePoints() })
    var sermon = context.servicePlan.state.plan.sermon
    subscriptions.append(
      context.servicePlan.store.observeChanges { [weak context] state in
        guard state.plan.sermon != sermon else { return }
        sermon = state.plan.sermon
        context?.followLivePoints()
      })
    _ = makeFirstResponder(nil)
  }

  private func place(_ view: NSView) {
    view.translatesAutoresizingMaskIntoConstraints = false
    root.addSubview(view, positioned: .below, relativeTo: toast)
    NSLayoutConstraint.activate([
      view.leadingAnchor.constraint(equalTo: root.leadingAnchor), view.trailingAnchor.constraint(equalTo: root.trailingAnchor),
      view.topAnchor.constraint(equalTo: root.topAnchor), view.bottomAnchor.constraint(equalTo: root.bottomAnchor),
    ])
    keepFocusRingOnTop()
  }

  private func route(_ event: NSEvent) -> Bool {
    if keys?.handle(event) ?? false { return true }
    let isHeld = event.isARepeat && OperatorWindow.heldKeys.contains(event.keyCode) && KeyboardState.focusedField(in: self) == nil
    return isHeld
  }

  private func warnAboutService(_ hasFailed: Bool) {
    guard hasFailed != hadServiceFailure else { return }
    hadServiceFailure = hasFailed
    if hasFailed && context.workspace.state.section != .service { notify("No se pudo guardar Mi servicio.") }
  }

  private func askAbout(_ video: UnplayableVideo?) {
    guard video != askedVideo else { return }
    askedVideo = video
    if let video = video { askAboutVideo(in: self, context: context, video: video) }
  }

  public var isConfirmedClosing: Bool { isClosing }

  public func confirmClose() -> Deferred<Bool> {
    if isClosing { return .value(true) }
    return closeGuard.confirmClose().map { [weak self] canClose in
      if canClose { self?.isClosing = true }
      return canClose
    }
  }

  public func windowShouldClose(_ sender: NSWindow) -> Bool {
    if isClosing { return true }
    confirmClose().onValue { [weak self] canClose in
      if canClose { self?.close() }
    }
    return false
  }

  public func windowWillClose(_ notification: Notification) {
    subscriptions.removeAll()
    keys = nil
    onKeyDown = nil
    onPointerDown = nil
    onClosed?()
  }

  public func notify(_ text: String) { toast.show(text) }

  public func askWhereToProject(title: String) -> Deferred<ProjectionTarget?> {
    Presenter.askWhereToProject(in: self, context: context, title: title, isTurningOn: false)
  }

  public func askWhereToTurnOn(title: String) -> Deferred<ProjectionTarget?> {
    Presenter.askWhereToProject(in: self, context: context, title: title, isTurningOn: true)
  }

  public func askConfirmation(icon: AppIcon, title: String, message: String, confirmLabel: String) -> Deferred<Bool> {
    Presenter.askConfirmation(in: self, icon: icon, title: title, message: message, confirmLabel: confirmLabel)
  }

  public func askToFinish(hasOutputs: Bool) -> Deferred<CloseChoice> { Presenter.askToFinish(in: self, hasOutputs: hasOutputs) }

  public func showPoints(at pointId: String?) { Presenter.showPoints(in: self, context: context, at: pointId) }

  public func showBookPicker() {
    if KeyboardState.focusedField(in: self) != nil { _ = makeFirstResponder(nil) }
    BookPickerSheet(context: context, passageLabel: nil) { _ in }.present(over: self)
  }

  public func showPassagePicker(confirmLabel: String) -> Deferred<ProjectableContent?> {
    Deferred { [weak self] finish in
      guard let self = self else { return finish(.success(nil)) }
      BookPickerSheet(context: self.context, passageLabel: confirmLabel) { finish(.success($0)) }.present(over: self)
    }
  }

  public var window: NSWindow? { self }

  public func showSongEditor(_ song: Song?) {
    operatorScreen?.showSongEditor(song, in: self) { [weak self] created in self?.showSongBackground(songId: created.id, title: created.title) }
  }

  public func showAnnouncementEditor(_ announcement: Announcement) { operatorScreen?.showAnnouncementEditor(announcement, in: self) }

  public func showSongBackground(songId: String, title: String) { operatorScreen?.showSongBackground(songId: songId, title: title, in: self) }

  public func showKeyboardHelp(_ section: LibrarySection) {
    var sheet: KeyboardHelpSheet?
    let created = KeyboardHelpSheet(section: section)
    sheet = created
    created.present(over: self) {
      _ = sheet
      sheet = nil
    }
  }

  public func showAnimations() { operatorScreen?.chooseAnimation(in: self) }

  public func showImageGallery() { operatorScreen?.showImageGallery(in: self) }
}
