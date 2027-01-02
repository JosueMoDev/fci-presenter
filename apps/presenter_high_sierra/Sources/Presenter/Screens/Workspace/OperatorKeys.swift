import AppKit
import Core

private let arrows: Set<UInt16> = [KeyCode.up, KeyCode.down, KeyCode.left, KeyCode.right]
private let enters: Set<UInt16> = [KeyCode.enter, KeyCode.numpadEnter]
private let keyF1: UInt16 = 122
private let keyK: UInt16 = 40
private let keyL: UInt16 = 37
private let keyN: UInt16 = 45
private let keyP: UInt16 = 35

public final class OperatorKeys {
  private let screen: Screen
  private weak var window: NSWindow?
  private let searchTarget: () -> NSView?
  private let focusTab: () -> Void
  private var subscriptions: [Subscription] = []

  public init(screen: Screen, window: NSWindow, searchTarget: @escaping () -> NSView?, focusTab: @escaping () -> Void) {
    self.screen = screen
    self.window = window
    self.searchTarget = searchTarget
    self.focusTab = focusTab
    let marks = screen.context.marks
    var section = screen.context.workspace.state.section
    subscriptions.append(
      screen.context.workspace.store.observeChanges { [weak marks] workspace in
        guard workspace.section != section else { return }
        section = workspace.section
        marks?.clear()
      })
    subscriptions.append(screen.context.steps.store.observeChanges { [weak marks] _ in marks?.clear() })
  }

  private var context: AppContext { screen.context }

  public func pointerDown() {
    context.lineNumber.discard()
    unfocusControl()
    context.marks.clear()
  }

  public func handle(_ event: NSEvent) -> Bool {
    guard let window = window else { return false }
    if let owner = FocusDirection.focusedView(in: window) as? OwnsKeys, owner.ownsKey(event) { return false }
    let handlers: [(NSEvent) -> KeyAction?] = [
      projectionKeys, focusArrows, markKeys, verseKeys, versionKeys, screenKeys, sectionKeys, commandKeys,
    ]
    for handler in handlers {
      if let action = handler(event) {
        action.perform(event)
        return true
      }
    }
    return false
  }

  private var focusedField: NSTextView? { KeyboardState.focusedField(in: window) }

  private var isEditingText: Bool { KeyboardState.isEditingText(in: window) }

  private var focusedControl: NSView? {
    guard let window = window, focusedField == nil, let view = window.firstResponder as? NSView else { return nil }
    return view === window.contentView ? nil : view
  }

  private func unfocusControl() {
    if focusedControl != nil { window?.makeFirstResponder(nil) }
  }

  private func leaveField() {
    if focusedField != nil { window?.makeFirstResponder(nil) }
    context.lineNumber.discard()
  }

  private var openContent: ProjectableContent? { context.workspace.state.content }

  private var visibleChapter: BibleChapter? {
    openContent?.origin.module == BibleChapter.module ? context.bible.state.chapter : nil
  }

  private var isVerseReady: Bool {
    guard context.verseFocus.state != nil, let chapter = visibleChapter else { return false }
    guard let live = context.projection.state.liveContent?.origin else { return true }
    return !chapter.isSameReadingAs(live)
  }

  private var isArrangingService: Bool {
    let workspace = context.workspace.state
    return workspace.section == .service && workspace.content == nil
  }

  private func projectionKeys(_ event: NSEvent) -> KeyAction? {
    let flags = event.modifierFlags
    let hasModifier = flags.contains(.command) || flags.contains(.control) || flags.contains(.option)
    guard focusedField == nil, !hasModifier else { return nil }
    let projection = context.projection
    let lineNumber = context.lineNumber
    let isVerseReady = self.isVerseReady
    let isWritingNumber = lineNumber.state != nil
    let discardingNumber = { (action: @escaping () -> Void) -> KeyAction in
      KeyAction({
        lineNumber.discard()
        action()
      })
    }
    if let typed = event.characters, typed.count == 1, let digit = Int(typed) {
      return KeyAction({ lineNumber.addDigit(digit) })
    }
    if KeyboardState.hasOnlyShift(event) && arrows.contains(event.keyCode) { return nil }
    let video = context.video
    let hasVideo = video.state.clip != nil
    let hasSlideshow = context.slideshow.general != nil
    let isVideoGeneral = hasVideo && projection.state.liveFragment?.video != nil
    let isButtonFocused = KeyboardState.isButtonFocused(in: window)
    switch event.keyCode {
    case KeyCode.space where hasVideo && !isButtonFocused: return KeyAction({ video.toggle() })
    case KeyCode.space where hasSlideshow && !isButtonFocused:
      let slideshow = context.slideshow
      return KeyAction({ slideshow.toggle() })
    case KeyCode.right where isVideoGeneral && !isVerseReady: return discardingNumber { video.seekBy(videoStep) }
    case KeyCode.left where isVideoGeneral && !isVerseReady: return discardingNumber { video.seekBy(-videoStep) }
    case KeyCode.down where !isVerseReady, KeyCode.right where !isVerseReady: return discardingNumber { projection.next() }
    case KeyCode.up where !isVerseReady, KeyCode.left where !isVerseReady: return discardingNumber { projection.previous() }
    case KeyCode.enter where isWritingNumber, KeyCode.numpadEnter where isWritingNumber:
      return KeyAction({ lineNumber.confirm() })
    case KeyCode.escape where isWritingNumber: return KeyAction({ lineNumber.discard() })
    case KeyCode.escape where focusedControl != nil: return KeyAction({ [weak self] in self?.unfocusControl() })
    default: return nil
    }
  }

  private func focusArrows(_ event: NSEvent) -> KeyAction? {
    guard let direction = FocusDirection.of(event.keyCode), KeyboardState.hasOnlyShift(event), !isEditingText, let window = window
    else { return nil }
    let hasFocus = FocusDirection.focusedView(in: window).map { $0 !== window.contentView } ?? false
    return KeyAction({ [weak self] in
      if hasFocus { direction.move(in: window) } else { self?.focusTab() }
    }, repeats: true)
  }

  private func markKeys(_ event: NSEvent) -> KeyAction? {
    switch event.keyCode {
    case KeyCode.down: return vertical(event, 1)
    case KeyCode.up: return vertical(event, -1)
    case KeyCode.right: return stepMove(event, 1)
    case KeyCode.left: return stepMove(event, -1)
    case _ where enters.contains(event.keyCode): return markEnter(event).map { KeyAction($0) }
    case KeyCode.delete: return removal(event).map { KeyAction($0) }
    case KeyCode.escape: return markEscape(event).map { KeyAction($0) }
    default: return nil
    }
  }

  private func vertical(_ event: NSEvent, _ step: Int) -> KeyAction? {
    let marks = context.marks
    guard marks.hasItems else { return nil }
    if KeyboardState.hasNoModifier(event) && marks.isSearching { return KeyAction({ marks.move(step) }, repeats: true) }
    if isEditingText { return nil }
    if KeyboardState.hasOnlyCommand(event) {
      return KeyAction({ [weak self] in
        self?.leaveField()
        marks.move(step)
      }, repeats: true)
    }
    guard KeyboardState.hasOnlyOption(event), let onMove = marks.marked?.onMove else { return nil }
    return KeyAction { onMove(step) }
  }

  private func stepMove(_ event: NSEvent, _ step: Int) -> KeyAction? {
    guard KeyboardState.hasOnlyOption(event), !isEditingText, isArrangingService else { return nil }
    let steps = context.steps
    return KeyAction { [weak self] in
      self?.leaveField()
      steps.move(step)
    }
  }

  private func markEnter(_ event: NSEvent) -> (() -> Void)? {
    let marks = context.marks
    let isWriting = focusedField != nil
    if isWriting && !marks.isSearching { return nil }
    guard let marked = marks.marked else { return nil }
    if KeyboardState.hasOnlyOption(event) { return marked.onProject }
    if KeyboardState.hasOnlyCommand(event) { return marked.onAdd }
    let belongsToControl = !isWriting && focusedControl != nil
    return KeyboardState.hasNoModifier(event) && !belongsToControl ? marked.onOpen : nil
  }

  private func removal(_ event: NSEvent) -> (() -> Void)? {
    KeyboardState.hasNoModifier(event) && focusedField == nil ? context.marks.marked?.onRemove : nil
  }

  private func markEscape(_ event: NSEvent) -> (() -> Void)? {
    guard KeyboardState.hasNoModifier(event) else { return nil }
    if focusedField != nil {
      return isArrangingService ? { [weak self] in self?.window?.makeFirstResponder(nil) } : nil
    }
    if context.verseFocus.state != nil { return nil }
    let marks = context.marks
    if marks.marked != nil { return { marks.clear() } }
    let workspace = context.workspace
    guard let content = workspace.state.content, workspace.state.section != .bible else { return nil }
    return {
      if marks.id == nil { marks.id = content.origin }
      workspace.close()
    }
  }

  private func verseKeys(_ event: NSEvent) -> KeyAction? {
    let step: Int
    switch event.keyCode {
    case KeyCode.down, KeyCode.right: step = 1
    case KeyCode.up, KeyCode.left: step = -1
    default: step = 0
    }
    if step != 0 && KeyboardState.hasNoModifier(event) { return verseProjection(step).map { KeyAction($0) } }
    switch event.keyCode {
    case KeyCode.down, KeyCode.up: return verseMovement(event, step).map { KeyAction($0, repeats: true) }
    case _ where enters.contains(event.keyCode): return verseEnter(event).map { KeyAction($0) }
    case KeyCode.escape where KeyboardState.hasNoModifier(event) && focusedField == nil:
      let focus = context.verseFocus
      return KeyAction { focus.clear() }
    default: return nil
    }
  }

  private func verseProjection(_ step: Int) -> (() -> Void)? {
    guard focusedField == nil, isVerseReady else { return nil }
    let context = self.context
    return {
      context.lineNumber.discard()
      context.bible.projectFocused(step: step)
    }
  }

  private func verseMovement(_ event: NSEvent, _ step: Int) -> (() -> Void)? {
    guard KeyboardState.hasOnlyCommand(event), !isEditingText, visibleChapter != nil else { return nil }
    let bible = context.bible
    return { [weak self] in
      self?.leaveField()
      if !bible.releaseRange() { bible.moveFocus(step) }
    }
  }

  private func verseEnter(_ event: NSEvent) -> (() -> Void)? {
    guard focusedField == nil else { return nil }
    let adds = KeyboardState.hasOnlyCommand(event)
    guard adds || KeyboardState.hasNoModifier(event), let chapter = visibleChapter else { return nil }
    let context = self.context
    return {
      guard let verse = context.verseFocus.state else { return }
      if adds { context.addVerseToService(chapter, verse) } else { context.bible.projectFocused() }
    }
  }

  private func versionKeys(_ event: NSEvent) -> KeyAction? {
    let step = event.keyCode == KeyCode.right ? 1 : event.keyCode == KeyCode.left ? -1 : 0
    guard step != 0, KeyboardState.hasOnlyOption(event), !isEditingText, context.workspace.state.section == .bible else { return nil }
    let context = self.context
    return KeyAction {
      let state = context.bible.state
      let versions = state.versions
      guard let current = state.version, versions.count >= 2, let index = versions.firstIndex(of: current) else { return }
      let next = ((index + step) % versions.count + versions.count) % versions.count
      context.useBibleVersion(versions[next])
    }
  }

  private func screenKeys(_ event: NSEvent) -> KeyAction? {
    guard event.keyCode == KeyCode.delete, !isEditingText else { return nil }
    let context = self.context
    if KeyboardState.hasOnlyCommand(event) { return KeyAction { context.clearScreen() } }
    if KeyboardState.hasOnlyOption(event) {
      return KeyAction {
        context.lineNumber.discard()
        context.projection.toggleMode(.textHidden)
      }
    }
    return nil
  }

  private func sectionKeys(_ event: NSEvent) -> KeyAction? {
    let step = event.keyCode == KeyCode.right ? 1 : event.keyCode == KeyCode.left ? -1 : 0
    guard step != 0, KeyboardState.hasOnlyCommand(event), !isEditingText else { return nil }
    let workspace = context.workspace
    return KeyAction { [weak self] in
      self?.leaveField()
      workspace.move(step)
    }
  }

  private func commandKeys(_ event: NSEvent) -> KeyAction? {
    if event.keyCode == keyF1 && !event.isARepeat {
      return KeyAction { [weak self] in self?.showHelp() }
    }
    guard KeyboardState.hasOnlyCommand(event) else { return nil }
    switch event.keyCode {
    case keyK: return KeyAction { [weak self] in self?.search() }
    case keyL: return KeyAction { [weak self] in self?.openBooks() }
    case keyN: return KeyAction { [weak self] in self?.create() }
    case keyP: return KeyAction { [weak self] in self?.projectTo() }
    default: return nil
    }
  }

  public func search() {
    unfocusControl()
    let workspace = context.workspace
    switch workspace.state.section {
    case .settings: return
    case .service:
      if workspace.state.content != nil { workspace.close() }
      if context.steps.step == .reading { return openBooks() }
    case .songs:
      if workspace.state.content != nil { workspace.close() }
    case .bible: break
    }
    DispatchQueue.main.async { [weak self] in
      guard let self = self, let target = self.searchTarget() else { return }
      self.window?.makeFirstResponder(target)
    }
  }

  public func create() {
    if context.workspace.state.section == .songs { screen.dialogs.showSongEditor(nil) }
  }

  public func projectTo() { context.marks.marked?.onProjectTo?() }

  public func showHelp() { screen.dialogs.showKeyboardHelp(context.workspace.state.section) }

  public func openBooks() {
    let context = self.context
    let workspace = context.workspace.state
    let isArranging = workspace.section == .service && workspace.content == nil
    if isArranging, context.choosePassageFor(context.steps.step) != nil { return }
    context.workspace.show(.bible)
    context.bible.ready.onValue { [weak self] _ in
      guard let self = self, let window = self.window, window.isVisible, !context.bible.state.books.isEmpty else { return }
      let isStillHere = context.workspace.state.section == .bible && window.attachedSheet == nil
      if isStillHere { context.prompts?.showBookPicker() }
    }
  }
}
