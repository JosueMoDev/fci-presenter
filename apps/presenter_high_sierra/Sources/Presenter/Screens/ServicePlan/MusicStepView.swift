import AppKit
import Core

public final class SongResultView: LiveView {
  private let onAdd: () -> Void

  public init(match: SongMatch, query: String, onAdd: @escaping () -> Void) {
    self.onAdd = onAdd
    super.init(frame: .zero)
    setAccessibilityIdentifier("song-result-\(match.song.id)")
    let title = AppLabel(match.song.title, font: AppFont.medium(14))
    let details = SongResultView.details(match, query)
    var texts: [NSView] = [title]
    if !details.isEmpty { texts.append(AppLabel(details, font: AppFont.regular(13), color: { $0.mutedText })) }
    let textsColumn = column(texts, spacing: 0)
    textsColumn.setContentHuggingPriority(.defaultLow, for: .horizontal)
    textsColumn.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    let add = AppLabel("Agregar", font: AppFont.medium(14), color: { $0.accent })
    add.setContentCompressionResistancePriority(.required, for: .horizontal)
    _ = pin(row([textsColumn, add], spacing: Spacing.medium), Insets.symmetric(horizontal: 15, vertical: 9))
    setAccessibilityElement(true)
    setAccessibilityRole(.button)
    setAccessibilityLabel([match.song.title, details].filter { !$0.isEmpty }.joined(separator: ", "))
  }

  public required init?(coder: NSCoder) { nil }

  private static func details(_ match: SongMatch, _ query: String) -> String {
    var parts: [String] = []
    if !match.song.artists.isEmpty { parts.append(match.song.artists.joined(separator: ", ")) }
    if let phrase = phrase(match, query) { parts.append("En la letra: “…\(phrase)…”") }
    return parts.joined(separator: " · ")
  }

  private static func phrase(_ match: SongMatch, _ query: String) -> String? {
    guard let index = match.lineIndex else { return nil }
    let lines = projectableLines(match.song.lyrics)
    guard index < lines.count else { return nil }
    let phrases = lines[index].components(separatedBy: "\n")
    let words = searchWords(query)
    return phrases.first { matchesWords($0, words) } ?? phrases.joined(separator: " / ")
  }

  public override func mouseDown(with event: NSEvent) {}

  public override func mouseUp(with event: NSEvent) {
    if bounds.contains(convert(event.locationInWindow, from: nil)) { onAdd() }
  }

  public override func accessibilityPerformPress() -> Bool {
    onAdd()
    return true
  }
}

public final class SongSearchView: LiveView {
  private static let maxResultsHeight: CGFloat = 280

  private let context: AppContext
  private let field = AppTextField(placeholder: "Nombre, artista o parte de la letra")
  private let marks: MarkGroupView
  private let resultsHolder = FlippedView()
  private var latest: [SongMatch]?
  private var hasFailed = false
  private var search: Subscription?

  public init(context: AppContext) {
    self.context = context
    marks = MarkGroupView(marks: context.marks, searchField: field)
    super.init(frame: .zero)
    field.setAccessibilityIdentifier("song-search")
    field.setAccessibilityLabel("Nombre, artista o parte de la letra")
    field.onChange = { [weak self] _ in self?.searchNow() }
    field.onKey = { [weak self] event in
      guard event.keyCode == KeyCode.escape, KeyboardState.hasNoModifier(event) else { return false }
      self?.leave()
      return true
    }
    let box = FieldBox(field, isTall: true, leading: IconView(.search, size: 20, color: { $0.mutedText }))
    box.look = { BoxLook(fill: $0.raised, border: $0.fieldBorder, radius: Spacing.controlRadius) }
    resultsHolder.translatesAutoresizingMaskIntoConstraints = false
    _ = marks.pin(stretchedColumn([box, resultsHolder], spacing: Spacing.small))
    _ = pin(marks)
    onChange(context.servicePlan.store) { [weak self] in self?.show() }
    show()
  }

  public required init?(coder: NSCoder) { nil }

  public var searchTarget: NSView { field }

  private var query: String { field.text }

  private func searchNow() {
    search?.cancel()
    hasFailed = false
    guard !searchWords(query).isEmpty else {
      latest = nil
      return show()
    }
    let asked = query
    search = context.ports.songs.search(asked) { [weak self] result in
      DispatchQueue.main.async {
        guard let self = self, self.query == asked else { return }
        switch result {
        case .success(let matches):
          self.latest = matches
          self.hasFailed = false
        case .failure:
          self.latest = nil
          self.hasFailed = true
        }
        self.show()
      }
    }
    show()
  }

  private var found: [SongMatch]? {
    guard !searchWords(query).isEmpty, let matches = latest else { return nil }
    let added = Set(context.servicePlan.state.plan.itemsIn(.music).map { $0.content.origin.id })
    return matches.filter { !added.contains($0.song.id) }
  }

  private func idOf(_ match: SongMatch) -> AnyHashable { "song-result|\(match.song.id)" }

  private func show() {
    let shown = found
    let context = self.context
    marks.group.show(
      (shown ?? []).map { match in Markable(id: idOf(match), onOpen: { [weak self] in self?.add(match.song) }) }, query: query)
    resultsHolder.removeAllSubviews()
    if let shown = shown {
      _ = resultsHolder.pin(results(shown, context))
    } else if !searchWords(query).isEmpty {
      _ = resultsHolder.pin(message(hasFailed ? "No se pudo buscar. Intenta de nuevo." : "Buscando…"))
    }
    resultsHolder.isHidden = resultsHolder.subviews.isEmpty
  }

  private func message(_ text: String) -> NSView { AppLabel(text, font: AppFont.body, color: { $0.mutedText }, lines: 0) }

  private func results(_ shown: [SongMatch], _ context: AppContext) -> NSView {
    if shown.isEmpty {
      return message((latest?.isEmpty ?? true) ? "No hay canciones que coincidan." : "Ya está en este servicio.")
    }
    let list = BoxView { BoxLook(fill: $0.background, border: $0.border, radius: Spacing.controlRadius) }
    list.wantsLayer = true
    list.layer?.cornerRadius = Spacing.controlRadius
    list.layer?.masksToBounds = true
    let rows = shown.map { match -> NSView in
      MarkFrame(
        marks: context.marks, id: idOf(match),
        child: SongResultView(match: match, query: query) { [weak self] in self?.add(match.song) })
    }
    let document = FlippedView()
    document.translatesAutoresizingMaskIntoConstraints = false
    _ = document.pin(stretchedColumn(rows))
    let scroll = NSScrollView()
    scroll.translatesAutoresizingMaskIntoConstraints = false
    scroll.drawsBackground = false
    scroll.hasVerticalScroller = true
    scroll.autohidesScrollers = true
    scroll.documentView = document
    NSLayoutConstraint.activate([
      document.leadingAnchor.constraint(equalTo: scroll.contentView.leadingAnchor),
      document.trailingAnchor.constraint(equalTo: scroll.contentView.trailingAnchor),
      document.topAnchor.constraint(equalTo: scroll.contentView.topAnchor),
      scroll.heightAnchor.constraint(equalTo: document.heightAnchor).withPriority(.defaultHigh),
      scroll.heightAnchor.constraint(lessThanOrEqualToConstant: SongSearchView.maxResultsHeight),
    ])
    _ = list.pin(scroll)
    guard shown.first?.isSimilar ?? false else { return list }
    return stretchedColumn([message("Parecidas"), list], spacing: Spacing.small)
  }

  private func add(_ song: Song) {
    context.servicePlan.add(song.toProjectable())
    field.text = ""
    latest = nil
    search?.cancel()
    show()
    _ = window?.makeFirstResponder(field)
  }

  private func leave() {
    field.text = ""
    latest = nil
    search?.cancel()
    show()
    _ = window?.makeFirstResponder(nil)
  }
}

public final class MusicStepView: LiveView, ServiceStepView {
  private let context: AppContext
  private let marks: MarkGroupView
  private let songSearch: SongSearchView
  private let inService = FlippedView()

  public init(context: AppContext) {
    self.context = context
    marks = MarkGroupView(marks: context.marks)
    songSearch = SongSearchView(context: context)
    super.init(frame: .zero)
    inService.translatesAutoresizingMaskIntoConstraints = false
    let label = AppLabel("En este servicio", font: AppFont.regular(13), color: { $0.mutedText })
    let labelBox = FlippedView()
    labelBox.translatesAutoresizingMaskIntoConstraints = false
    _ = labelBox.pin(label, Insets(top: 20, left: 0, bottom: Spacing.small, right: 0))
    _ = inService.pin(stretchedColumn([labelBox, ServiceItemListView(context: context, section: .music)]))
    _ = marks.pin(stretchedColumn([songSearch, inService]))
    _ = pin(marks)
    watch(context.servicePlan.store) { [weak self] state in
      guard let self = self else { return }
      self.inService.isHidden = !state.plan.isReady(.music)
      self.marks.group.show(markableItems(self.context, .music))
    }
  }

  public required init?(coder: NSCoder) { nil }

  public var searchTarget: NSView? { songSearch.searchTarget }
}
