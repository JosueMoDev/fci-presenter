import AppKit
import Core

public func announcementIcon(isOffering: Bool = false) -> NSView {
  let onDark = NSColor(hex: isOffering ? 0xFFF2_C14E : 0xFF7C_C4F5)
  let onLight = NSColor(hex: isOffering ? 0xFF8A_5A00 : 0xFF0B_629C)
  let color: (Palette) -> NSColor = { $0.isDark ? onDark : onLight }
  let tile = BoxView { BoxLook(fill: color($0).withAlphaComponent(0.18), radius: Spacing.small) }
  tile.translatesAutoresizingMaskIntoConstraints = false
  let icon = IconView(isOffering ? .coins : .megaphone, size: 20, color: color)
  tile.addSubview(icon)
  NSLayoutConstraint.activate([
    tile.widthAnchor.constraint(equalToConstant: 32), tile.heightAnchor.constraint(equalToConstant: 32),
    icon.centerXAnchor.constraint(equalTo: tile.centerXAnchor), icon.centerYAnchor.constraint(equalTo: tile.centerYAnchor),
  ])
  let holder = FlippedView()
  holder.translatesAutoresizingMaskIntoConstraints = false
  _ = holder.pin(tile, Insets(top: 0, left: 0, bottom: 0, right: 4))
  return holder
}

public func markableItems(_ context: AppContext, _ section: ServiceSection) -> [Markable] {
  let items = context.servicePlan.state.plan.itemsIn(section)
  return items.enumerated().map { index, item in
    Markable(
      id: item.content.origin,
      onOpen: { [weak context] in _ = context?.openItem(item.content) },
      onProject: { [weak context] in _ = context?.playOrStop(item.content, stopsWhenLive: section != .files) },
      onProjectTo: { [weak context] in _ = context?.chooseAndProject(item.content) },
      onRemove: { [weak context] in context?.askAndRemove(item, index) },
      onMove: { [weak context] step in
        let target = index + step
        guard target >= 0, target < items.count else { return }
        _ = context?.servicePlan.move(section, index, target)
      })
  }
}

public final class ServiceItemTile: LiveView {
  private static let numberWidth: CGFloat = 20

  public init(context: AppContext, item: ServiceItem, index: Int) {
    super.init(frame: .zero)
    let content = item.content
    let isLive = isLiveIn(context.projection.state, content.origin)
    var leading: NSView?
    var note: String?
    switch item.section {
    case .music:
      let number = AppLabel("\(index + 1)", font: AppFont.body, color: { $0.mutedText })
      number.widthAnchor.constraint(equalToConstant: ServiceItemTile.numberWidth).isActive = true
      leading = number
    case .announcements:
      leading = announcementIcon()
      note = "Solo este culto"
    case .reading, .verses, .files:
      break
    }
    let row = ServiceRowView(
      context: context, title: content.title, isLive: isLive, content: content, leading: leading, note: note,
      identifier: "plan-\(item.section)-\(index)",
      onRemove: { [weak context] in context?.removeItem(item, index) },
      onOpen: { [weak context] in _ = context?.openItem(content) })
    _ = pin(row)
    if item.section == .music {
      context.ports.songs.find(content.origin.id).onValue { [weak self, weak context] song in
        guard let self = self, let context = context, let song = song, !song.artists.isEmpty, !isLive else { return }
        self.removeAllSubviews()
        _ = self.pin(
          ServiceRowView(
            context: context, title: content.title, isLive: isLive, content: content, leading: leading,
            note: song.artists.joined(separator: ", "), identifier: "plan-\(item.section)-\(index)",
            onRemove: { [weak context] in context?.removeItem(item, index) },
            onOpen: { [weak context] in _ = context?.openItem(content) }))
      }
    }
  }

  public required init?(coder: NSCoder) { nil }
}

public final class ServiceItemListView: LiveView {
  private let context: AppContext
  private let section: ServiceSection
  private let column = ReorderableColumn(spacing: Spacing.small)
  private var shownKey: String?

  public init(context: AppContext, section: ServiceSection) {
    self.context = context
    self.section = section
    super.init(frame: .zero)
    column.onReorder = { [weak context] from, to in _ = context?.servicePlan.move(section, from, to) }
    _ = pin(column)
    let refresh: () -> Void = { [weak self] in self?.refresh() }
    onChange(context.servicePlan.store, refresh)
    onChange(context.projection.store, refresh)
    refresh()
  }

  public required init?(coder: NSCoder) { nil }

  private func refresh() {
    let items = context.servicePlan.state.plan.itemsIn(section)
    let live = context.projection.state.liveContent?.origin
    let key = items.map { "\($0.content.hashValue)|\($0.content.origin == live)" }.joined(separator: ";")
      + "#\(context.projection.state.liveFragment?.id ?? "")"
    guard key != shownKey else { return }
    shownKey = key
    column.isEnabled = items.count > 1
    column.setRows(
      items.enumerated().map { index, item in
        MarkFrame(marks: context.marks, id: item.content.origin, child: ServiceItemTile(context: context, item: item, index: index))
      })
  }
}
