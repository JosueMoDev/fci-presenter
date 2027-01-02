import AppKit
import Core

public final class FragmentTileView: LiveView {
  private let box = BoxView { _ in BoxLook() }
  private let number = AppLabel("", font: AppFont.regular(14))
  private let text = AppLabel("", font: AppFont.regular(15), lines: 0)
  private let liveIcon = IconView(.live, size: 22, color: { $0.accent })
  private var isLive = false
  private let onTap: () -> Void

  public init(number value: Int, text words: String, isLive live: Bool, onTap: @escaping () -> Void) {
    self.onTap = onTap
    super.init(frame: .zero)
    number.setText("\(value)")
    text.setText(words)
    isLive = live
    liveIcon.isHidden = !live
    number.setContentHuggingPriority(.required, for: .horizontal)
    let content = row([number, text, liveIcon], spacing: Spacing.medium, alignment: .centerY)
    _ = box.pin(content, Insets(top: 12, left: Spacing.medium, bottom: 12, right: Spacing.medium))
    _ = pin(box)
    setAccessibilityElement(true)
    setAccessibilityRole(.button)
    setAccessibilityLabel("Línea \(value): \(words)")
    setAccessibilitySelected(live)
    paletteDidChange()
  }

  public required init?(coder: NSCoder) { nil }

  public override func paletteDidChange() {
    let live = isLive
    box.look = { palette in
      BoxLook(
        fill: live ? palette.accentSurface : palette.background, border: live ? palette.accent : palette.border,
        radius: Spacing.controlRadius)
    }
  }

  public override func mouseDown(with event: NSEvent) {}

  public override func mouseUp(with event: NSEvent) {
    if bounds.contains(convert(event.locationInWindow, from: nil)) { onTap() }
  }

  public override func accessibilityPerformPress() -> Bool {
    onTap()
    return true
  }
}

public final class FragmentListView: LiveView {
  private let stack = column([], spacing: Spacing.small)
  private let context: AppContext
  private var tiles: [FragmentTileView] = []

  public init(context: AppContext) {
    self.context = context
    super.init(frame: .zero)
    _ = pin(stack)
    watch(context.workspace.store) { [weak self] _ in self?.rebuild() }
    watchChanges(context.projection.store) { [weak self] _ in self?.rebuild() }
  }

  public required init?(coder: NSCoder) { nil }

  private func rebuild() {
    stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
    tiles = []
    guard let content = context.workspace.state.content else { return }
    let projection = context.projection.state
    let isLiveContent = projection.liveContent?.origin == content.origin
    for (index, fragment) in content.fragments.enumerated() {
      let isLive = isLiveContent && projection.liveFragment == fragment
      let tile = FragmentTileView(number: index + 1, text: fragment.text, isLive: isLive) { [weak context] in
        context?.projection.project(content, fragment)
      }
      stack.addArrangedSubview(tile)
      tile.leadingAnchor.constraint(equalTo: stack.leadingAnchor).isActive = true
      tile.trailingAnchor.constraint(equalTo: stack.trailingAnchor).isActive = true
      tiles.append(tile)
    }
  }
}

public final class RelatedSongsView: LiveView {
  private let stack = column([], spacing: Spacing.small)
  private let screen: Screen
  private let finder: RelatedSongsFinder
  private let songId: String
  private var related: [RelatedSong] = []

  public init(screen: Screen, finder: RelatedSongsFinder, songId: String) {
    self.screen = screen
    self.finder = finder
    self.songId = songId
    super.init(frame: .zero)
    _ = pin(stack, Insets(top: Spacing.large, left: 0, bottom: 0, right: 0))
    isHidden = true
    finder.related(songId) { [weak self] found in
      self?.related = found
      self?.rebuild()
    }
    watchChanges(screen.context.servicePlan.store) { [weak self] _ in self?.rebuild() }
  }

  public required init?(coder: NSCoder) { nil }

  private func rebuild() {
    stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
    isHidden = related.isEmpty
    guard !related.isEmpty else { return }
    let heading = AppLabel.overline("Relacionadas")
    heading.setAccessibilityRole(.staticText)
    stack.addArrangedSubview(heading)
    let planned = Set(screen.context.servicePlan.state.items.map { $0.content.origin })
    for item in related {
      let content = item.song.toProjectable()
      let tile = RelatedSongTileView(
        related: item, isInService: planned.contains(content.origin),
        onOpen: { [weak screen] in screen?.context.workspace.open(content) },
        onAdd: { [weak screen] in screen?.context.addToService(content) })
      stack.addArrangedSubview(tile)
      tile.leadingAnchor.constraint(equalTo: stack.leadingAnchor).isActive = true
      tile.trailingAnchor.constraint(equalTo: stack.trailingAnchor).isActive = true
    }
  }
}

public final class RelatedSongTileView: LiveView {
  private let onOpen: () -> Void

  public init(related: RelatedSong, isInService: Bool, onOpen: @escaping () -> Void, onAdd: @escaping () -> Void) {
    self.onOpen = onOpen
    super.init(frame: .zero)
    let box = BoxView { BoxLook(border: $0.border, radius: Spacing.controlRadius) }
    let shared = (related.labels + (related.phrase.map { ["Letra: «\($0)»"] } ?? [])).joined(separator: " · ")
    let title = AppLabel(related.song.title, font: AppFont.regular(15))
    let subtitle = AppLabel(shared, font: AppFont.regular(13), color: { $0.mutedText }, lines: 2)
    let trailing: NSView
    if isInService {
      trailing = AppLabel("En Mi servicio", font: AppFont.regular(13), color: { $0.mutedText })
    } else {
      let add = AppButton("", kind: .icon, icon: .add, onPress: onAdd)
      add.toolTip = "Agregar al servicio"
      add.setAccessibilityLabel("Agregar al servicio")
      trailing = add
    }
    let content = row(
      [IconView(.music, size: 24, color: { $0.accent }), column([title, subtitle], spacing: 2), spacer(), trailing],
      spacing: Spacing.medium)
    _ = box.pin(content, Insets(top: 8, left: Spacing.medium, bottom: 8, right: isInService ? 12 : 4))
    _ = pin(box)
    setAccessibilityElement(true)
    setAccessibilityRole(.button)
    setAccessibilityLabel("\(related.song.title). \(shared)")
  }

  public required init?(coder: NSCoder) { nil }

  public override func mouseDown(with event: NSEvent) {}

  public override func mouseUp(with event: NSEvent) {
    if bounds.contains(convert(event.locationInWindow, from: nil)) { onOpen() }
  }

  public override func accessibilityPerformPress() -> Bool {
    onOpen()
    return true
  }
}
