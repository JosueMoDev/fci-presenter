import AppKit

public final class KeyboardHelpSheet: PaletteWindow {
  private static let size = NSSize(width: 640, height: 680)
  private static let keysWidth: CGFloat = 150
  private var isClosed = false
  private var onClose: (() -> Void)?
  private let closeButton: AppButton

  public init(section: LibrarySection) {
    closeButton = AppButton("Cerrar", kind: .outlined)
    super.init(contentRect: NSRect(origin: .zero, size: KeyboardHelpSheet.size), styleMask: [.titled], backing: .buffered, defer: true)
    setAccessibilityTitle("Teclas")
    setAccessibilityIdentifier("keyboard-help")
    closeButton.onPress = { [weak self] in self?.close() }
    let root = QuestionRoot()
    let header = FlippedView()
    header.translatesAutoresizingMaskIntoConstraints = false
    _ = header.pin(
      row([AppLabel("Teclas", font: AppFont.title), spacer(), closeButton], spacing: 0),
      Insets.symmetric(horizontal: Spacing.large, vertical: Spacing.medium))
    let groups = stretchedColumn(helpFor(section).map(KeyboardHelpSheet.group), spacing: Spacing.large)
    let scroll = visibleScroll(groups, padding: Insets.all(Spacing.large))
    let height = scroll.heightAnchor.constraint(equalTo: groups.heightAnchor, constant: Spacing.large * 2)
    height.priority = .defaultLow
    height.isActive = true
    root.pin(stretchedColumn([header, BoxView { BoxLook(fill: $0.border) }.fixed(height: 1), scroll]))
    root.widthAnchor.constraint(equalToConstant: KeyboardHelpSheet.size.width).isActive = true
    root.heightAnchor.constraint(lessThanOrEqualToConstant: KeyboardHelpSheet.size.height).isActive = true
    contentView = root
  }

  public func present(over parent: NSWindow?, onClose: (() -> Void)? = nil) {
    self.onClose = onClose
    usePalette((parent as? PaletteHost)?.palette ?? .dark)
    if let parent = parent {
      setContentSize(NSSize(width: min(KeyboardHelpSheet.size.width, parent.frame.width - 80), height: min(KeyboardHelpSheet.size.height, parent.frame.height - 48)))
      parent.beginSheet(self) { _ in }
    } else {
      center()
      makeKeyAndOrderFront(nil)
    }
    _ = makeFirstResponder(closeButton)
  }

  public override func cancelOperation(_ sender: Any?) { close() }

  public override func close() {
    guard !isClosed else { return }
    isClosed = true
    if let parent = sheetParent { parent.endSheet(self) } else { orderOut(nil) }
    onClose?()
    onClose = nil
  }

  private static func group(_ group: HelpGroup) -> NSView {
    let title = AppLabel(group.title, font: AppFont.semibold(15))
    let entries = group.keys.map { entry -> NSView in
      let keys = AppLabel(keysFor(entry.keys, isApple: true), font: AppFont.semibold(14)).fixed(width: keysWidth)
      let action = AppLabel(entry.action, font: AppFont.body, color: { $0.mutedText }, lines: 0)
      action.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
      return row([keys, action], spacing: 0, alignment: .top)
    }
    let view = stretchedColumn([title] + entries, spacing: Spacing.small)
    view.setAccessibilityIdentifier("help-\(group.name)")
    return view
  }
}
