import AppKit
import Core

public final class ContentPanelView: LiveView {
  private let screen: Screen
  private let content: ProjectableContent
  private let artists = AppLabel("", font: AppFont.body, color: { $0.mutedText })

  public init(screen: Screen, content: ProjectableContent) {
    self.screen = screen
    self.content = content
    super.init(frame: .zero)
    let context = screen.context
    let module = content.origin.module
    let isChapter = module == BibleChapter.module
    let isFile = module == ServiceFile.module
    let isSong = module == Song.module
    let back = AppButton("Volver", kind: .outlined, icon: .left) { [weak context] in context?.workspace.close() }
    var top: [NSView] = [back, isChapter ? spacer() : heading(isFile: isFile)]
    if isSong { top.append(SongBackgroundButton(screen: screen, song: content)) }
    if !isChapter && !isFile { top.append(ContentActionsButton(screen: screen, origin: content.origin)) }
    let topBox = FlippedView()
    topBox.translatesAutoresizingMaskIntoConstraints = false
    _ = topBox.pin(row(top, spacing: Spacing.medium), Insets.all(Spacing.medium))
    var parts: [NSView] = [topBox]
    if isSong { parts.append(SongBackgroundNotice(context: context, songId: content.origin.id)) }
    parts.append(BoxView { BoxLook(fill: $0.border) }.fixed(height: 1))
    parts.append(body(isChapter: isChapter, isFile: isFile, isSong: isSong))
    _ = pin(stretchedColumn(parts))
    if isSong {
      context.ports.songs.find(content.origin.id).onValue { [weak self] song in
        let names = song?.artists.joined(separator: ", ") ?? ""
        self?.artists.setText(names)
        self?.artists.isHidden = names.isEmpty
      }
    }
  }

  public required init?(coder: NSCoder) { nil }

  private func heading(isFile: Bool) -> NSView {
    var lines: [NSView] = []
    if isFile { lines.append(AppLabel.overline(contentCountLabel(content))) }
    lines.append(AppLabel(content.title, font: AppFont.title, lines: 2))
    artists.isHidden = true
    artists.setAccessibilityIdentifier("open-song-artists")
    lines.append(artists)
    let heading = column(lines, spacing: 0)
    heading.setContentHuggingPriority(.defaultLow, for: .horizontal)
    return heading
  }

  private func body(isChapter: Bool, isFile: Bool, isSong: Bool) -> NSView {
    let context = screen.context
    if ServiceFile.isVideo(content) { return VideoSummaryView(context: context, content: content) }
    if isFile { return PictureGridView(context: context, content: content) }
    if isChapter { return ChapterReaderView(context: context) }
    var items: [NSView] = [FragmentListView(context: context)]
    if isSong {
      items.append(RelatedSongsView(screen: screen, finder: context.relatedSongs, songId: content.origin.id))
    }
    return visibleScroll(stretchedColumn(items), padding: Insets.all(Spacing.medium))
  }
}
