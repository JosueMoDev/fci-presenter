import AppKit
import Core

public final class SectionTab: NSButton, PaletteObserver, DrawsOwnFocus {
  public let section: LibrarySection
  private let iconView: IconView
  private let label: AppLabel
  private let badge = BoxView { BoxLook(fill: $0.accentSurface, radius: 8) }
  private let badgeText = AppLabel("", font: AppFont.semibold(11), color: { $0.accent })
  private let onTap: () -> Void
  private var isFocused = false
  private var shownCount = 0
  public var isCurrent = false { didSet { paletteDidChange() } }

  public init(section: LibrarySection, onTap: @escaping () -> Void) {
    self.section = section
    self.onTap = onTap
    iconView = IconView(section.icon, size: 20)
    label = AppLabel(section.label, font: AppFont.body)
    super.init(frame: .zero)
    title = ""
    isBordered = false
    focusRingType = .none
    translatesAutoresizingMaskIntoConstraints = false
    target = self
    action = #selector(pressed)
    setAccessibilityLabel(section.label)
    setAccessibilityRole(.radioButton)
    setAccessibilityIdentifier("section-\(section)")
    badgeText.alignment = .center
    _ = badge.pin(badgeText, Insets.symmetric(horizontal: 6, vertical: 1))
    badge.heightAnchor.constraint(greaterThanOrEqualToConstant: 16).isActive = true
    badge.widthAnchor.constraint(greaterThanOrEqualToConstant: 16).isActive = true
    label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    let content = row([iconView, label, badge], spacing: Spacing.small)
    addSubview(content)
    NSLayoutConstraint.activate([
      content.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Spacing.medium),
      content.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -Spacing.medium),
      content.topAnchor.constraint(equalTo: topAnchor, constant: Spacing.medium),
      content.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Spacing.medium),
    ])
    setContentHuggingPriority(.required, for: .horizontal)
  }

  public required init?(coder: NSCoder) { nil }

  public override var acceptsFirstResponder: Bool { true }

  public override var canBecomeKeyView: Bool { true }

  public var hasIcon = true { didSet { iconView.isHidden = !hasIcon } }

  public func show(count: Int) {
    badge.isHidden = count == 0
    badgeText.setText("\(count)")
    shownCount = count
  }

  public func paletteDidChange() {
    let color: (Palette) -> NSColor = { [isCurrent] in isCurrent ? $0.accent : $0.mutedText }
    iconView.color = color
    label.color = color
    needsDisplay = true
  }

  public override func accessibilityValue() -> Any? {
    let parts = [isCurrent ? "Elegida" : nil, shownCount > 0 ? "\(shownCount)" : nil].compactMap { $0 }
    return parts.isEmpty ? nil : parts.joined(separator: ", ")
  }

  public override func becomeFirstResponder() -> Bool {
    isFocused = true
    needsDisplay = true
    return true
  }

  public override func resignFirstResponder() -> Bool {
    isFocused = false
    needsDisplay = true
    return true
  }

  public override func keyDown(with event: NSEvent) {
    let isPress = event.keyCode == KeyCode.enter || event.keyCode == KeyCode.numpadEnter || event.keyCode == KeyCode.space
    if isPress && KeyboardState.hasNoModifier(event) {
      if !event.isARepeat { onTap() }
      return
    }
    super.keyDown(with: event)
  }

  public override func draw(_ dirtyRect: NSRect) {
    if isCurrent {
      palette.accent.setFill()
      NSRect(x: 0, y: 0, width: bounds.width, height: 2).fill()
    }
    if isFocused {
      let ring = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: 4, yRadius: 4)
      ring.lineWidth = 2
      palette.focus.setStroke()
      ring.stroke()
    }
  }

  public override var isFlipped: Bool { false }

  @objc private func pressed() { onTap() }
}

public final class SectionTabsView: LiveView {
  private static let minWidthWithIcons: CGFloat = 900

  private let screen: Screen
  public private(set) var tabs: [LibrarySection: SectionTab] = [:]

  public init(screen: Screen) {
    self.screen = screen
    super.init(frame: .zero)
    let context = screen.context
    let ordered = LibrarySection.allCases.map { section -> SectionTab in
      let tab = SectionTab(section: section) { [weak self] in self?.show(section) }
      tabs[section] = tab
      return tab
    }
    let help = AppButton("?", kind: .icon) { [weak self] in
      guard let self = self else { return }
      self.screen.dialogs.showKeyboardHelp(self.screen.context.workspace.state.section)
    }
    help.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.font = AppFont.semibold(16)
      look.foreground = palette.mutedText
      return look
    }
    help.toolTip = "Teclas"
    help.setAccessibilityLabel("Teclas")
    let border = BoxView { BoxLook(fill: $0.border) }.fixed(height: 1)
    let line = row(ordered + [spacer(), help], spacing: 0)
    _ = pin(stretchedColumn([line, border]))
    watch(context.workspace.store) { [weak self] workspace in
      self?.tabs.forEach { section, tab in tab.isCurrent = section == workspace.section }
    }
    watch(context.servicePlan.store) { [weak self] service in
      self?.tabs[.service]?.show(count: service.items.count)
    }
    tabs.forEach { section, tab in if section != .service { tab.show(count: 0) } }
  }

  public required init?(coder: NSCoder) { nil }

  public override func layout() {
    super.layout()
    let hasIcon = bounds.width >= SectionTabsView.minWidthWithIcons
    tabs.values.forEach { if $0.hasIcon != hasIcon { $0.hasIcon = hasIcon } }
  }

  public func focus(_ section: LibrarySection) {
    guard let tab = tabs[section] else { return }
    window?.makeFirstResponder(tab)
  }

  private func show(_ section: LibrarySection) {
    let workspace = screen.context.workspace
    if section != workspace.state.section {
      workspace.show(section)
    } else if section != .bible {
      workspace.close()
    }
  }
}
