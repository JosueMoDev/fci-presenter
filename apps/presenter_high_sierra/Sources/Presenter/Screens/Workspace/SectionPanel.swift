import AppKit
import Core

public final class SectionPanel: LiveView {
  private let screen: Screen
  private let card = BoxView.panelCard()
  private var shown: (section: LibrarySection, content: ProjectableContent?)?
  private var current: NSView?
  private var cardConstraints: [NSLayoutConstraint] = []

  public init(screen: Screen) {
    self.screen = screen
    super.init(frame: .zero)
    card.translatesAutoresizingMaskIntoConstraints = false
    addSubview(card)
    watch(screen.context.workspace.store) { [weak self] workspace in self?.show(workspace.section, workspace.content) }
  }

  public required init?(coder: NSCoder) { nil }

  public var searchTarget: NSView? {
    switch current {
    case let songs as SongLibraryView: return songs.searchField
    case let bible as BibleLibraryView: return bible.searchField
    case let service as ServicePlanPanel: return service.searchTarget
    default: return nil
    }
  }

  public override func layout() {
    super.layout()
    (current as? ServicePlanPanel)?.availableHeight = bounds.height
  }

  private func show(_ section: LibrarySection, _ content: ProjectableContent?) {
    let opened = section == .bible ? nil : content
    if let shown = shown, shown.section == section, shown.content == opened { return }
    shown = (section, opened)
    let view = makeView(section, opened)
    current = view
    card.removeAllSubviews()
    _ = card.pin(view)
    NSLayoutConstraint.deactivate(cardConstraints)
    let isArranging = section == .service && opened == nil
    cardConstraints = [
      card.topAnchor.constraint(equalTo: topAnchor), card.leadingAnchor.constraint(equalTo: leadingAnchor),
      card.trailingAnchor.constraint(equalTo: trailingAnchor),
      isArranging ? card.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor) : card.bottomAnchor.constraint(equalTo: bottomAnchor),
    ]
    NSLayoutConstraint.activate(cardConstraints)
    if let service = view as? ServicePlanPanel { service.availableHeight = bounds.height }
  }

  private func makeView(_ section: LibrarySection, _ content: ProjectableContent?) -> NSView {
    if let content = content { return ContentPanelView(screen: screen, content: content) }
    switch section {
    case .songs: return SongLibraryView(screen: screen)
    case .bible: return BibleLibraryView(screen: screen)
    case .service: return ServicePlanPanel(context: screen.context)
    case .settings: return SettingsPanel(screen: screen)
    }
  }
}
