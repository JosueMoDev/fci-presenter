import AppKit
import Core

public final class IntervalPickerView: LiveView {
  public init(context: AppContext, group: ProjectableContent) {
    super.init(frame: .zero)
    let intervals: [SlideInterval?] = [nil] + SlideInterval.allCases.map { Optional($0) }
    let buttons: [NSView] = intervals.map { interval in
      ChoiceButton(interval.map { "\($0.seconds) s" } ?? "No", isSelected: group.interval == interval) { [weak context] in
        context?.changeInterval(group, interval)
      }
    }
    _ = pin(WrapView(spacing: Spacing.small, items: [AppLabel("Pasar solas", font: AppFont.body)] + buttons))
  }

  public required init?(coder: NSCoder) { nil }
}

public final class PictureTileItem: NSCollectionViewItem {
  public static let identifier = NSUserInterfaceItemIdentifier("picture-tile")

  public override func loadView() {
    view = PictureTileView()
  }

  public var tile: PictureTileView? { view as? PictureTileView }
}

public final class PictureTileView: BoxView {
  private var thumbnail: PictureThumbnailView?
  private let number = AppLabel("", font: AppFont.semibold(14))
  private let text = AppLabel("", font: AppFont.regular(13), color: { $0.mutedText })
  private let liveIcon = IconView(.live, size: 18, color: { $0.positive })
  private let actions = FlippedView()
  private var onProject: (() -> Void)?
  private var isLive = false

  public init() {
    super.init { _ in BoxLook() }
    look = { [weak self] palette in
      let isLive = self?.isLive ?? false
      var look = BoxLook(fill: palette.raised, border: isLive ? palette.positive : palette.border, radius: Spacing.controlRadius)
      look.borderWidth = isLive ? 2 : 1
      return look
    }
    wantsLayer = true
    layer?.masksToBounds = true
    actions.translatesAutoresizingMaskIntoConstraints = false
    setAccessibilityElement(true)
    setAccessibilityRole(.button)
  }

  public required init?(coder: NSCoder) { nil }

  public func show(
    cache: PictureCache, number value: Int, fragment: Fragment, isLive live: Bool, actions buttons: [NSView]?,
    onProject project: @escaping () -> Void
  ) {
    isLive = live
    onProject = project
    paletteDidChange()
    if thumbnail == nil { build(cache) }
    if let picture = fragment.picture { thumbnail?.show(picture) }
    number.setText("\(value)")
    text.setText(fragment.picture?.page == nil ? fragment.text : "")
    liveIcon.isHidden = !live
    actions.removeAllSubviews()
    actions.isHidden = buttons == nil
    if let buttons = buttons { _ = actions.pin(row([spacer()] + buttons, spacing: 0)) }
    setAccessibilityLabel("\(value), \(fragment.text)\(live ? ", en vivo" : "")")
    setAccessibilitySelected(live)
  }

  private func build(_ cache: PictureCache) {
    let view = PictureThumbnailView(cache: cache)
    thumbnail = view
    let label = row([number, text, spacer(), liveIcon], spacing: Spacing.small)
    let labelBox = FlippedView()
    labelBox.translatesAutoresizingMaskIntoConstraints = false
    _ = labelBox.pin(label, Insets.symmetric(horizontal: 12, vertical: 0))
    labelBox.heightAnchor.constraint(equalToConstant: 44).isActive = true
    actions.heightAnchor.constraint(equalToConstant: Spacing.tallControlHeight).isActive = true
    _ = pin(stretchedColumn([view, labelBox, actions]))
  }

  public override func mouseDown(with event: NSEvent) {}

  public override func mouseUp(with event: NSEvent) {
    let point = convert(event.locationInWindow, from: nil)
    if bounds.contains(point), actions.isHidden || point.y < actions.frame.minY || !isFlipped { onProject?() }
  }

  public override var isFlipped: Bool { true }

  public override func accessibilityPerformPress() -> Bool {
    onProject?()
    return true
  }
}

public final class PictureGridView: LiveView, NSCollectionViewDataSource, NSCollectionViewDelegateFlowLayout {
  private static let maxTileWidth: CGFloat = 240
  private static let labelHeight: CGFloat = 44
  private static let actionsHeight: CGFloat = 44
  private static let aspectRatio: CGFloat = 16 / 9

  private let context: AppContext
  private let content: ProjectableContent
  private let isGroup: Bool
  private let collection = NSCollectionView()
  private let layoutFlow = NSCollectionViewFlowLayout()
  private var live: String?

  public init(context: AppContext, content: ProjectableContent) {
    self.context = context
    self.content = content
    isGroup = ServiceFile.isGroup(content)
    super.init(frame: .zero)
    layoutFlow.minimumLineSpacing = Spacing.medium
    layoutFlow.minimumInteritemSpacing = Spacing.medium
    layoutFlow.sectionInset = NSEdgeInsets(top: Spacing.medium, left: Spacing.medium, bottom: Spacing.medium, right: Spacing.medium)
    collection.collectionViewLayout = layoutFlow
    collection.dataSource = self
    collection.delegate = self
    collection.isSelectable = false
    collection.backgroundColors = [.clear]
    collection.register(PictureTileItem.self, forItemWithIdentifier: PictureTileItem.identifier)
    let scroll = NSScrollView()
    scroll.translatesAutoresizingMaskIntoConstraints = false
    scroll.documentView = collection
    scroll.hasVerticalScroller = true
    scroll.drawsBackground = false
    scroll.autohidesScrollers = false
    var parts: [NSView] = []
    if isGroup {
      let picker = FlippedView()
      picker.translatesAutoresizingMaskIntoConstraints = false
      _ = picker.pin(IntervalPickerView(context: context, group: content), Insets(top: Spacing.medium, left: Spacing.medium, bottom: 0, right: Spacing.medium))
      parts.append(picker)
    }
    parts.append(scroll)
    _ = pin(stretchedColumn(parts))
    live = liveId(context.projection.state)
    watch(context.projection.store) { [weak self] state in
      guard let self = self else { return }
      let next = self.liveId(state)
      guard next != self.live else { return }
      self.live = next
      self.collection.reloadData()
    }
  }

  public required init?(coder: NSCoder) { nil }

  private func liveId(_ state: ProjectionState) -> String? {
    state.liveContent?.origin == content.origin ? state.liveFragment?.id : nil
  }

  public override func layout() {
    super.layout()
    layoutFlow.invalidateLayout()
  }

  public func collectionView(_ collectionView: NSCollectionView, numberOfItemsInSection section: Int) -> Int {
    content.fragments.count
  }

  public func collectionView(_ collectionView: NSCollectionView, layout collectionViewLayout: NSCollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> NSSize {
    let width = collectionView.bounds.width - Spacing.medium
    let columns = max(1, (width / (PictureGridView.maxTileWidth + Spacing.medium)).rounded(.up))
    let tileWidth = floor(width / columns - Spacing.medium)
    let height = tileWidth / PictureGridView.aspectRatio + PictureGridView.labelHeight + (isGroup ? PictureGridView.actionsHeight : 0)
    return NSSize(width: max(1, tileWidth), height: height)
  }

  public func collectionView(_ collectionView: NSCollectionView, itemForRepresentedObjectAt indexPath: IndexPath) -> NSCollectionViewItem {
    let item = collectionView.makeItem(withIdentifier: PictureTileItem.identifier, for: indexPath)
    let index = indexPath.item
    guard let tile = (item as? PictureTileItem)?.tile, index < content.fragments.count else { return item }
    let fragment = content.fragments[index]
    let isLive = fragment.id == live
    let content = self.content
    tile.show(
      cache: context.pictures.thumbnails, number: index + 1, fragment: fragment, isLive: isLive,
      actions: isGroup ? actions(index, isLive: isLive) : nil
    ) { [weak context] in context?.projection.project(content, fragment) }
    return item
  }

  private func actions(_ index: Int, isLive: Bool) -> [NSView] {
    let content = self.content
    let context = self.context
    let last = content.fragments.count - 1
    return [
      iconButton(.left, "Mover antes", isEnabled: index > 0) { [weak context] in
        context?.updateGroup(ServiceFile.moveImage(content, index, index - 1))
      },
      iconButton(.right, "Mover después", isEnabled: index < last) { [weak context] in
        context?.updateGroup(ServiceFile.moveImage(content, index, index + 1))
      },
      iconButton(.close, isLive ? "Está en vivo" : "Quitar imagen", isEnabled: !isLive) { [weak context] in
        context?.updateGroup(ServiceFile.withoutImage(content, index))
      },
    ]
  }

  private func iconButton(_ icon: AppIcon, _ tooltip: String, isEnabled: Bool, _ action: @escaping () -> Void) -> NSView {
    let button = AppButton("", kind: .icon, icon: icon, onPress: action)
    button.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.iconSize = 18
      return look
    }
    button.toolTip = tooltip
    button.setAccessibilityLabel(tooltip)
    button.isEnabled = isEnabled
    return button
  }
}
