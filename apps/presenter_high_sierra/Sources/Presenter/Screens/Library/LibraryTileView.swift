import AppKit
import Core

public final class LibraryTileView: LiveView {
  private let box = BoxView { _ in BoxLook() }
  private let iconView = IconView(nil, size: 24, color: { $0.accent })
  private let title = AppLabel("", font: AppFont.regular(15), lines: 2)
  private let subtitle = AppLabel("", font: AppFont.regular(13), color: { $0.mutedText }, lines: 2)
  private let quick = AppButton("", kind: .icon, icon: .live)
  private let trash = AppButton("", kind: .icon, icon: .trash)
  private let add = AppButton("", kind: .icon, icon: .add)
  private var isLive = false
  public var onOpen: (() -> Void)?

  public override init(frame: NSRect = .zero) {
    super.init(frame: frame)
    trash.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.foreground = palette.mutedText
      return look
    }
    trash.toolTip = "Borrar"
    trash.setAccessibilityLabel("Borrar")
    add.toolTip = "Agregar al servicio"
    add.setAccessibilityLabel("Agregar al servicio")
    [quick, trash, add].forEach { $0.refusesFirstResponder = true }
    let texts = column([title, subtitle], spacing: 2)
    let buttons = row([quick, trash, add], spacing: 0)
    let content = row([iconView, texts, spacer(), buttons], spacing: Spacing.small)
    _ = box.pin(content, Insets(top: 8, left: Spacing.small, bottom: 8, right: 0))
    _ = pin(box, Insets.symmetric(horizontal: Spacing.small))
    setAccessibilityElement(true)
    setAccessibilityRole(.button)
  }

  public required init?(coder: NSCoder) { nil }

  public func show(
    content: ProjectableContent, icon: AppIcon, subtitle text: String, isLive live: Bool, quickTooltip: String?,
    onQuick: (() -> Void)?, onDelete: @escaping () -> Void, onAdd: @escaping () -> Void, onOpen open: @escaping () -> Void
  ) {
    iconView.icon = icon
    title.setText(content.title)
    subtitle.setText(text)
    subtitle.isHidden = text.isEmpty
    quick.isHidden = onQuick == nil
    quick.onPress = onQuick
    quick.toolTip = quickTooltip
    quick.setAccessibilityLabel(quickTooltip)
    trash.onPress = onDelete
    add.onPress = onAdd
    onOpen = open
    isLive = live
    setAccessibilityLabel(text.isEmpty ? content.title : "\(content.title), \(text)")
    paletteDidChange()
  }

  public override func paletteDidChange() {
    let live = isLive
    box.look = { palette in
      BoxLook(fill: live ? palette.accentSurface : nil, border: live ? palette.accent : nil, radius: Spacing.controlRadius)
    }
  }

  public override func mouseDown(with event: NSEvent) {}

  public override func mouseUp(with event: NSEvent) {
    let point = convert(event.locationInWindow, from: nil)
    if bounds.contains(point) { onOpen?() }
  }

  public override func accessibilityPerformPress() -> Bool {
    onOpen?()
    return true
  }
}

public final class LibrarySearchField: FieldBox {
  private let section: LibrarySection
  private let queries: LibraryQueries

  public init(section: LibrarySection, queries: LibraryQueries, hint: String) {
    self.section = section
    self.queries = queries
    let field = AppTextField(placeholder: hint, text: queries.query(section))
    let shortcut = AppLabel("⌘ K", font: AppFont.regular(13), color: { $0.mutedText })
    super.init(field, leading: IconView(.search, size: 20, color: { $0.mutedText }), trailing: shortcut)
    field.onChange = { [weak self] query in self?.search(query) }
    field.onKey = { [weak self] event in
      guard event.keyCode == KeyCode.escape, KeyboardState.hasNoModifier(event) else { return false }
      self?.leave()
      return true
    }
  }

  public required init?(coder: NSCoder) { nil }

  public func leave() {
    field.text = ""
    search("")
    field.window?.makeFirstResponder(nil)
  }

  private func search(_ query: String) { queries.search(section, query) }
}

public func emptyMessage(_ text: String) -> NSView {
  let holder = FlippedView()
  holder.translatesAutoresizingMaskIntoConstraints = false
  let label = AppLabel(text, font: AppFont.regular(14), color: { $0.mutedText }, lines: 0)
  label.alignment = .center
  holder.addSubview(label)
  NSLayoutConstraint.activate([
    label.centerXAnchor.constraint(equalTo: holder.centerXAnchor),
    label.centerYAnchor.constraint(equalTo: holder.centerYAnchor),
    label.leadingAnchor.constraint(greaterThanOrEqualTo: holder.leadingAnchor, constant: Spacing.medium),
  ])
  return holder
}
