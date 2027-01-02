import AppKit
import Core

private enum ScreenLayout: Equatable {
  case sideBySide
  case stacked(isSplit: Bool)
}

public final class ProjectionScreen: LiveView {
  private static let panelBase: CGFloat = 560
  private static let contentBase: CGFloat = 620
  private static let minWidthSideBySide = panelBase + contentBase + Spacing.medium
  private static let minWidthSplit: CGFloat = 1000
  private static let stackedPanelShare: CGFloat = 0.6
  private static let tallPanelShare: CGFloat = 0.7
  private static let minTallHeight: CGFloat = 560
  private static let liveShare: CGFloat = 6
  private static let toolsShare: CGFloat = 5

  private let screen: Screen
  public let tabs: SectionTabsView
  public let sections: SectionPanel
  private let live: LivePanelView
  private let backgrounds: BackgroundPickerView
  private let clock: ClockCardView
  private let area = FlippedView()
  private let preview = FlippedView()
  private var shownLayout: ScreenLayout?
  private var shownShare: CGFloat?
  private var areaConstraints: [NSLayoutConstraint] = []
  private var previewWidth: NSLayoutConstraint?

  public init(screen: Screen) {
    self.screen = screen
    tabs = SectionTabsView(screen: screen)
    sections = SectionPanel(screen: screen)
    live = LivePanelView(screen: screen)
    backgrounds = BackgroundPickerView(screen: screen)
    clock = ClockCardView(screen: screen)
    super.init(frame: .zero)
    area.translatesAutoresizingMaskIntoConstraints = false
    preview.translatesAutoresizingMaskIntoConstraints = false
    sections.translatesAutoresizingMaskIntoConstraints = false
    live.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
    area.addSubview(preview)
    area.addSubview(sections)
    _ = pin(stretchedColumn([tabs, area], spacing: Spacing.medium), Insets.all(Spacing.medium))
    onChange(screen.context.video.store) { [weak self] in self?.needsLayout = true }
    setAccessibilityChildren([tabs, sections, preview])
  }

  public required init?(coder: NSCoder) { nil }

  public func focusCurrentTab() {
    if let tab = tabs.tabs[screen.context.workspace.state.section] { window?.makeFirstResponder(tab) }
  }

  public override func setFrameSize(_ newSize: NSSize) {
    super.setFrameSize(newSize)
    needsLayout = true
  }

  public override func layout() {
    super.layout()
    let before = (shownLayout, shownShare, previewWidth?.constant)
    adapt()
    if before.0 != shownLayout || before.1 != shownShare || before.2 != previewWidth?.constant { super.layout() }
  }

  private var areaSize: NSSize {
    NSSize(
      width: bounds.width - Spacing.medium * 2, height: bounds.height - Spacing.medium * 3 - tabs.frame.height)
  }

  private func adapt() {
    let width = areaSize.width
    let next: ScreenLayout = width >= ProjectionScreen.minWidthSideBySide ? .sideBySide : .stacked(isSplit: width >= ProjectionScreen.minWidthSplit)
    let hasVideo = screen.context.video.state.clip != nil
    if case .stacked(let isSplit) = next {
      let share = isSplit || hasVideo ? ProjectionScreen.tallPanelShare : ProjectionScreen.stackedPanelShare
      if next != shownLayout || share != shownShare { arrange(next, share: share) }
      clock.isCompact = !isSplit && areaSize.height * share < ProjectionScreen.minTallHeight
    } else {
      if next != shownLayout { arrange(next, share: 1) }
      previewWidth?.constant = ProjectionScreen.panelBase + (width - ProjectionScreen.minWidthSideBySide) / 2
      clock.isCompact = areaSize.height < ProjectionScreen.minTallHeight
    }
  }

  private func arrange(_ layout: ScreenLayout, share: CGFloat) {
    let isFirst = shownLayout == nil
    shownLayout = layout
    shownShare = share
    NSLayoutConstraint.deactivate(areaConstraints)
    previewWidth = nil
    preview.removeAllSubviews()
    let isSplit = layout == .stacked(isSplit: true)
    _ = preview.pin(isSplit ? splitPreview() : columnPreview())
    switch layout {
    case .sideBySide:
      let width = preview.widthAnchor.constraint(equalToConstant: ProjectionScreen.panelBase)
      previewWidth = width
      areaConstraints = [
        preview.leadingAnchor.constraint(equalTo: area.leadingAnchor), preview.topAnchor.constraint(equalTo: area.topAnchor),
        preview.bottomAnchor.constraint(lessThanOrEqualTo: area.bottomAnchor), width,
        sections.leadingAnchor.constraint(equalTo: preview.trailingAnchor, constant: Spacing.medium),
        sections.trailingAnchor.constraint(equalTo: area.trailingAnchor), sections.topAnchor.constraint(equalTo: area.topAnchor),
        sections.bottomAnchor.constraint(equalTo: area.bottomAnchor),
      ]
    case .stacked:
      areaConstraints = [
        preview.leadingAnchor.constraint(equalTo: area.leadingAnchor), preview.trailingAnchor.constraint(equalTo: area.trailingAnchor),
        preview.topAnchor.constraint(equalTo: area.topAnchor),
        preview.heightAnchor.constraint(lessThanOrEqualTo: area.heightAnchor, multiplier: share),
        sections.topAnchor.constraint(equalTo: preview.bottomAnchor, constant: Spacing.medium),
        sections.leadingAnchor.constraint(equalTo: area.leadingAnchor), sections.trailingAnchor.constraint(equalTo: area.trailingAnchor),
        sections.bottomAnchor.constraint(equalTo: area.bottomAnchor),
      ]
    }
    let hugs = preview.heightAnchor.constraint(equalToConstant: 0)
    hugs.priority = NSLayoutConstraint.Priority(rawValue: 249)
    areaConstraints.append(hugs)
    NSLayoutConstraint.activate(areaConstraints)
    if !isFirst { needsLayout = true }
  }

  private func columnPreview() -> NSView {
    stretchedColumn([live, backgrounds, clock], spacing: Spacing.medium)
  }

  private func splitPreview() -> NSView {
    let tools = stretchedColumn([backgrounds, clock], spacing: Spacing.medium)
    let pair = FlippedView()
    pair.translatesAutoresizingMaskIntoConstraints = false
    pair.addSubview(live)
    pair.addSubview(tools)
    live.translatesAutoresizingMaskIntoConstraints = false
    let share = ProjectionScreen.liveShare / (ProjectionScreen.liveShare + ProjectionScreen.toolsShare)
    NSLayoutConstraint.activate([
      live.leadingAnchor.constraint(equalTo: pair.leadingAnchor), live.topAnchor.constraint(equalTo: pair.topAnchor),
      live.bottomAnchor.constraint(lessThanOrEqualTo: pair.bottomAnchor),
      live.widthAnchor.constraint(equalTo: pair.widthAnchor, multiplier: share, constant: -Spacing.medium * share),
      tools.leadingAnchor.constraint(equalTo: live.trailingAnchor, constant: Spacing.medium),
      tools.trailingAnchor.constraint(equalTo: pair.trailingAnchor), tools.topAnchor.constraint(equalTo: pair.topAnchor),
      tools.bottomAnchor.constraint(lessThanOrEqualTo: pair.bottomAnchor),
    ])
    return pair
  }
}
