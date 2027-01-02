import AppKit
import Core

public final class SettingsPanel: LiveView {
  private static let sidePadding: CGFloat = 22
  private static let topPadding: CGFloat = 12
  private static let footerPadding: CGFloat = 11
  private let screen: Screen
  private var draft: AppSettings
  private let document = FlippedView()
  private let scroll: NSScrollView
  private let reset = AppButton("Restablecer", kind: .text)
  private let apply = AppButton("Aplicar", kind: .filled)
  private var fits: Bool?

  public init(screen: Screen) {
    self.screen = screen
    draft = screen.context.settings.state
    document.translatesAutoresizingMaskIntoConstraints = false
    scroll = visibleScroll(document, padding: Insets.symmetric(horizontal: SettingsPanel.sidePadding, vertical: SettingsPanel.topPadding))
    super.init(frame: .zero)
    reset.onPress = { [weak self] in self?.change(AppSettings()) }
    apply.onPress = { [weak self] in self?.applyDraft() }
    let footer = FlippedView()
    footer.translatesAutoresizingMaskIntoConstraints = false
    _ = footer.pin(
      row([spacer(), reset, apply], spacing: Spacing.small),
      Insets.symmetric(horizontal: SettingsPanel.sidePadding, vertical: SettingsPanel.footerPadding))
    _ = pin(stretchedColumn([scroll, divider(), footer]))
    onChange(screen.context.settings.store) { [weak self] in self?.build() }
    onChange(screen.context.bible.store) { [weak self] in self?.build() }
    build()
  }

  public required init?(coder: NSCoder) { nil }

  public override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    build()
  }

  public override func layout() {
    super.layout()
    if SettingsColumns.fitIn(window) != fits { build() }
  }

  private func divider() -> NSView { BoxView { BoxLook(fill: $0.border) }.fixed(height: 1) }

  private func section(_ title: String, _ child: NSView) -> NSView {
    stretchedColumn([AppLabel(title, font: AppFont.semibold(15)), child], spacing: 10)
  }

  private func build() {
    let context = screen.context
    let applied = context.settings.state
    let fitsNow = SettingsColumns.fitIn(window)
    fits = fitsNow
    let offset = scroll.contentView.bounds.origin
    document.removeAllSubviews()
    let theme = section("Tema de proyección", themeOptions(context, theme: draft.theme, fits: fitsNow) { [weak self] theme in
      guard let self = self else { return }
      self.change(self.draft.with(theme: theme))
    })
    let bible = section("Biblia", defaultVersionPicker(context, chosenId: draft.versionId) { [weak self] id in
      guard let self = self else { return }
      self.change(self.draft.with(defaultVersionId: .some(id)))
    })
    let appearance = section("Apariencia", appearancePicker(chosen: draft.appearance) { [weak self] chosen in
      guard let self = self else { return }
      self.change(self.draft.with(appearance: chosen))
    })
    let folder = AssetFolderPicker(context: context, location: draft.assetLocation, isApplied: draft.assetLocation == applied.assetLocation) {
      [weak self] location in
      guard let self = self else { return }
      self.change(self.draft.with(assetLocation: .some(location)))
    }
    _ = document.pin(
      stretchedColumn([theme, divider(), SettingsColumns.make(bible, appearance, fits: fitsNow), folder], spacing: SettingsColumns.rowGap))
    reset.isEnabled = !SettingsPanel.isSame(draft, AppSettings())
    apply.isEnabled = !SettingsPanel.isSame(draft, applied)
    layoutSubtreeIfNeeded()
    scroll.contentView.scroll(to: offset)
    scroll.reflectScrolledClipView(scroll.contentView)
  }

  private static func isSame(_ one: AppSettings, _ other: AppSettings) -> Bool {
    one.versionId == other.versionId && one.theme == other.theme && one.assetLocation == other.assetLocation
      && one.appearance == other.appearance
  }

  private func change(_ next: AppSettings) {
    draft = next
    build()
  }

  private func applyDraft() {
    let next = draft
    let context = screen.context
    let previous = context.settings.state
    screen.applySettings(next, in: window).onValue { [weak self] message in
      guard self?.window != nil else { return }
      if next.versionId != previous.versionId && context.settings.state.versionId == next.versionId {
        _ = context.bible.readIn(next.versionId)
      }
      if let message = message { context.notify(message) }
    }
  }
}
