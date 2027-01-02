import AppKit
import Core

public final class QuestionSheet: PaletteWindow {
  public static let defaultWidth: CGFloat = 522
  private var finish: (() -> Void)?
  public var onCancel: (() -> Void)?
  public var onReturn: (() -> Void)?
  public var onKey: ((NSEvent) -> Bool)?

  public init(
    icon: AppIcon?, title: String, detail: String? = nil, content: NSView, actions: [NSView],
    sideAction: NSView? = nil, width: CGFloat = QuestionSheet.defaultWidth
  ) {
    super.init(contentRect: NSRect(x: 0, y: 0, width: width, height: 200), styleMask: [.titled], backing: .buffered, defer: true)
    setAccessibilityTitle(title)
    let root = QuestionRoot()
    let header = row(
      [icon.map { iconTile($0, size: 48) }, QuestionSheet.titles(title, detail)].compactMap { $0 }, spacing: 14)
    let footerActions = row(actions, spacing: Spacing.small)
    let footer = row([sideAction, spacer(), footerActions].compactMap { $0 }, spacing: Spacing.small)
    let divider = BoxView { BoxLook(fill: $0.border) }.fixed(height: 1)
    let body = stretchedColumn([header, gap(Spacing.large - Spacing.small / 2), content], spacing: 0)
    root.pin(body, Insets(top: Spacing.large, left: Spacing.large, bottom: Spacing.large + 1 + 15 * 2 + Spacing.controlHeight, right: Spacing.large))
    root.addSubview(divider)
    root.addSubview(footer)
    NSLayoutConstraint.activate([
      divider.leadingAnchor.constraint(equalTo: root.leadingAnchor),
      divider.trailingAnchor.constraint(equalTo: root.trailingAnchor),
      footer.topAnchor.constraint(equalTo: divider.bottomAnchor, constant: 15),
      footer.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: Spacing.large),
      root.trailingAnchor.constraint(equalTo: footer.trailingAnchor, constant: Spacing.large),
      root.bottomAnchor.constraint(equalTo: footer.bottomAnchor, constant: 15),
      root.widthAnchor.constraint(equalToConstant: width),
    ])
    contentView = root
  }

  public func present(over parent: NSWindow?, palette: Palette, onClose: (() -> Void)? = nil) {
    usePalette(palette)
    finish = onClose
    guard let parent = parent else {
      center()
      makeKeyAndOrderFront(nil)
      return
    }
    parent.beginSheet(self) { _ in }
  }

  public func close(then after: (() -> Void)? = nil) {
    if let parent = sheetParent {
      parent.endSheet(self)
    } else {
      orderOut(nil)
    }
    finish?()
    finish = nil
    after?()
  }

  public override func sendEvent(_ event: NSEvent) {
    if event.type == .keyDown, let handle = onKey, handle(event) { return }
    let isReturn = event.keyCode == KeyCode.enter || event.keyCode == KeyCode.numpadEnter
    if event.type == .keyDown, isReturn, KeyboardState.hasNoModifier(event), let action = onReturn,
      !(firstResponder is NSButton)
    {
      if !event.isARepeat { action() }
      return
    }
    super.sendEvent(event)
  }

  public override func cancelOperation(_ sender: Any?) {
    if let cancel = onCancel { return cancel() }
    close()
  }

  private static func titles(_ title: String, _ detail: String?) -> NSView {
    let heading = AppLabel(title, font: AppFont.semibold(18), lines: 0)
    let parts: [NSView] = [heading] + (detail.map { [AppLabel($0, font: AppFont.regular(14), color: { $0.mutedText }, lines: 0)] } ?? [])
    return column(parts, spacing: 2)
  }
}

final class QuestionRoot: FlippedView, PaletteObserver, PaletteRoot {
  override func draw(_ dirtyRect: NSRect) {
    palette.panel.setFill()
    bounds.fill()
  }

  func paletteDidChange() { needsDisplay = true }
}

public func messageBox(_ message: String) -> NSView {
  BoxView.inset(AppLabel(message, font: AppFont.regular(14), lines: 0))
}

public func askConfirmation(
  in window: NSWindow?, icon: AppIcon, title: String, message: String, confirmLabel: String
) -> Deferred<Bool> {
  Deferred { finish in
    var sheet: QuestionSheet?
    var answered = false
    let answer = { (value: Bool) in
      guard !answered else { return }
      answered = true
      sheet?.close { finish(.success(value)) }
      sheet = nil
    }
    let cancel = AppButton("Cancelar", kind: .outlined) { answer(false) }
    let confirm = AppButton(confirmLabel, kind: .filled) { answer(true) }
    let created = QuestionSheet(
      icon: icon, title: title, content: messageBox(message), actions: [cancel, confirm])
    created.onCancel = { answer(false) }
    sheet = created
    created.present(over: window, palette: (window as? PaletteHost)?.palette ?? .dark)
    created.initialFirstResponder = cancel
    _ = created.makeFirstResponder(cancel)
  }
}
