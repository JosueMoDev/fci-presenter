import AppKit
import Core

public final class SongLibraryView: LiveView {
  private let screen: Screen
  private var library: ContentLibraryView?
  private var found: [SongMatch] = []
  private var search: Subscription?
  private var hasResult = false

  public init(screen: Screen) {
    self.screen = screen
    super.init(frame: .zero)
    let importButton = AppButton("Importar canciones", kind: .outlined, icon: .importFile)
    importButton.setAccessibilityIdentifier("import-songs")
    importButton.onPress = { [weak screen, weak importButton] in
      guard let button = importButton else { return }
      screen?.importSongs(from: button)
    }
    let library = ContentLibraryView(
      screen: screen, section: .songs, searchHint: "Buscar una canción…", emptyText: "Aún no hay canciones. Agrega la primera.",
      createLabel: "Nueva canción", onCreate: { [weak screen] in screen?.dialogs.showSongEditor(nil) },
      extraAction: importButton
    ) { [weak self] index, reused in self?.tile(index, reused) ?? NSView() }
    self.library = library
    _ = pin(library)
    watch(screen.context.queries.store(.songs)) { [weak self] query in self?.searchFor(query) }
    watchChanges(screen.context.projection.store) { [weak self] _ in self?.library?.table.reloadRows() }
  }

  public required init?(coder: NSCoder) { nil }

  public var searchField: AppTextField? { library?.search.field }

  private func searchFor(_ query: String) {
    search?.cancel()
    search = screen.context.ports.songs.search(query) { [weak self] result in
      DispatchQueue.main.async { self?.show(result) }
    }
  }

  private func show(_ result: Result<[SongMatch], Error>) {
    switch result {
    case .success(let matches):
      found = matches
      hasResult = true
      let isSimilar = matches.first?.isSimilar ?? false
      library?.show(
        heading: "\(isSimilar ? "Parecidas" : "Canciones") · \(matches.count)", items: matches.map(screen.markableSong),
        count: matches.count)
    case .failure:
      library?.show(heading: "Canciones · \(found.count)", items: [], count: hasResult ? found.count : nil, hasFailed: true)
    }
  }

  private func tile(_ index: Int, _ reused: NSView?) -> NSView {
    let view = (reused as? LibraryTileView) ?? LibraryTileView()
    guard index < found.count else { return view }
    let match = found[index]
    let content = match.song.toProjectable()
    let line = match.lineIndex.flatMap { $0 < content.fragments.count ? content.fragments[$0] : nil }
    let context = screen.context
    view.show(
      content: content, icon: LibrarySection.songs.icon,
      subtitle: line?.text.replacingOccurrences(of: "\n", with: " / ") ?? match.song.artists.joined(separator: ", "),
      isLive: context.projection.state.liveContent?.origin == content.origin, quickTooltip: "Proyectar esta línea",
      onQuick: line.map { fragment in { [weak context] in context?.openAndProject(content, fragment) } },
      onDelete: { [weak screen] in screen?.confirmAndDelete(content) },
      onAdd: { [weak context] in context?.servicePlan.add(content) },
      onOpen: { [weak context] in context?.workspace.open(content) })
    return view
  }
}
