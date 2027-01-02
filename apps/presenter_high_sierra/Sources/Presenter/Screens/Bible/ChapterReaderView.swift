import AppKit
import Core

public final class VersionChoicesView: LiveView {
  public init(versions: [BibleVersion], current: BibleVersion?, onChoose: @escaping (BibleVersion) -> Void) {
    super.init(frame: .zero)
    let buttons: [NSView] = versions.map { version in
      let button = ChoiceButton(version.abbreviation, isSelected: version == current) { onChoose(version) }
      button.toolTip = version.title
      return button
    }
    _ = pin(WrapView(spacing: Spacing.small, items: buttons))
  }

  public required init?(coder: NSCoder) { nil }
}

public final class ChapterHeaderView: LiveView {
  private static let clicks = "Clic proyecta · doble clic agrega al servicio"

  private let context: AppContext
  private let versionsHolder = FlippedView()
  private let hint = AppLabel("", font: AppFont.regular(12), color: { $0.mutedText }, lines: 2)
  private let loading = LoadingLine()
  private var shownVersions: ([BibleVersion], BibleVersion?)?

  public init(context: AppContext) {
    self.context = context
    super.init(frame: .zero)
    hint.alignment = .right
    versionsHolder.translatesAutoresizingMaskIntoConstraints = false
    let line = FlippedView()
    line.translatesAutoresizingMaskIntoConstraints = false
    line.addSubview(versionsHolder)
    line.addSubview(hint)
    NSLayoutConstraint.activate([
      versionsHolder.leadingAnchor.constraint(equalTo: line.leadingAnchor),
      versionsHolder.topAnchor.constraint(greaterThanOrEqualTo: line.topAnchor),
      versionsHolder.centerYAnchor.constraint(equalTo: line.centerYAnchor),
      versionsHolder.widthAnchor.constraint(equalTo: line.widthAnchor, multiplier: 0.6, constant: -Spacing.medium * 0.6),
      hint.leadingAnchor.constraint(equalTo: versionsHolder.trailingAnchor, constant: Spacing.medium),
      hint.trailingAnchor.constraint(equalTo: line.trailingAnchor),
      hint.centerYAnchor.constraint(equalTo: line.centerYAnchor),
      hint.topAnchor.constraint(greaterThanOrEqualTo: line.topAnchor),
    ])
    let lineBox = FlippedView()
    lineBox.translatesAutoresizingMaskIntoConstraints = false
    _ = lineBox.pin(line, Insets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small))
    _ = pin(stretchedColumn([lineBox, loading, BoxView { BoxLook(fill: $0.border) }.fixed(height: 1)]))
    watch(context.bible.store) { [weak self] state in self?.show(state) }
    watch(context.workspace.store) { [weak self] workspace in
      let isInBible = workspace.section == .bible
      self?.hint.setText(isInBible ? "\(ChapterHeaderView.clicks)\n⌥ ← → cambia de versión" : ChapterHeaderView.clicks)
    }
  }

  public required init?(coder: NSCoder) { nil }

  private func show(_ state: BibleState) {
    loading.isLoading = state.isLoading
    if let shown = shownVersions, shown.0 == state.versions, shown.1 == state.version { return }
    shownVersions = (state.versions, state.version)
    versionsHolder.removeAllSubviews()
    _ = versionsHolder.pin(
      VersionChoicesView(versions: state.versions, current: state.version) { [weak context] version in
        context?.useBibleVersion(version)
      })
  }
}

public final class ChapterReaderView: LiveView {
  private static let arrowSize: CGFloat = 48

  private let context: AppContext
  private let text: ChapterTextView
  private let previous: AppButton
  private let next: AppButton

  public init(context: AppContext) {
    self.context = context
    text = ChapterTextView(
      onProject: { [weak context] verse in context?.bible.project(verse) },
      onAdd: { [weak context] verse in
        guard let context = context, let chapter = context.bible.state.chapter else { return }
        context.addVerseToService(chapter, verse)
      })
    previous = ChapterReaderView.arrow(.left, "Capítulo anterior") { [weak context] in _ = context?.bible.openNeighbor(-1) }
    next = ChapterReaderView.arrow(.right, "Capítulo siguiente") { [weak context] in _ = context?.bible.openNeighbor(1) }
    super.init(frame: .zero)
    let scroll = NSScrollView()
    scroll.translatesAutoresizingMaskIntoConstraints = false
    scroll.hasVerticalScroller = true
    scroll.drawsBackground = false
    scroll.documentView = text
    scroll.contentInsets = NSEdgeInsets(top: 0, left: 0, bottom: Spacing.medium, right: 0)
    let pages = FlippedView()
    pages.translatesAutoresizingMaskIntoConstraints = false
    _ = pages.pin(scroll, Insets.symmetric(horizontal: Spacing.medium, vertical: 0))
    pages.addSubview(previous)
    pages.addSubview(next)
    NSLayoutConstraint.activate([
      previous.leadingAnchor.constraint(equalTo: pages.leadingAnchor, constant: Spacing.medium),
      previous.bottomAnchor.constraint(equalTo: pages.bottomAnchor, constant: -Spacing.medium),
      next.trailingAnchor.constraint(equalTo: pages.trailingAnchor, constant: -Spacing.medium),
      next.bottomAnchor.constraint(equalTo: pages.bottomAnchor, constant: -Spacing.medium),
    ])
    _ = pin(stretchedColumn([ChapterHeaderView(context: context), pages]))
    let refresh: () -> Void = { [weak self] in self?.refresh() }
    onChange(context.bible.store, refresh)
    onChange(context.projection.store, refresh)
    onChange(context.verseFocus.store, refresh)
    refresh()
  }

  public required init?(coder: NSCoder) { nil }

  private static func arrow(_ icon: AppIcon, _ tooltip: String, _ action: @escaping () -> Void) -> AppButton {
    let button = AppButton("", kind: .icon, icon: icon, onPress: action)
    button.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.height = arrowSize
      look.minWidth = arrowSize
      look.background = palette.raised
      look.border = palette.border
      look.radius = Spacing.controlRadius
      return look
    }
    button.toolTip = tooltip
    button.setAccessibilityLabel(tooltip)
    return button
  }

  private func refresh() {
    let bible = context.bible.state
    guard let chapter = bible.chapter else { return }
    let live = context.projection.state
    let origin = chapter.toProjectable().origin
    let isLive = live.liveContent?.origin == origin
    let marks = ChapterMarks(
      opening: bible.openings, selection: bible.selection, liveFragmentId: isLive ? live.liveFragment?.id : nil,
      liveRange: isLive ? chapter.liveRangeIn(live.liveContent) : nil, passage: bible.passage,
      focusedVerse: context.verseFocus.state)
    text.show(chapter, marks)
    previous.isEnabled = context.bible.neighborOf(chapter, -1) != nil
    next.isEnabled = context.bible.neighborOf(chapter, 1) != nil
  }
}
