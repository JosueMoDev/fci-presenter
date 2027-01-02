import AppKit
import Core

public final class BibleSearchField: LiveView {
  public let box: FieldBox
  private let context: AppContext
  private let error = AppLabel("No encuentro esa cita ni esas palabras.", font: AppFont.regular(12), color: { $0.danger })

  public init(context: AppContext) {
    self.context = context
    let field = AppTextField(placeholder: "Juan 3 16 o palabras", text: context.queries.query(.bible))
    box = FieldBox(
      field, leading: IconView(.search, size: 20, color: { $0.mutedText }),
      trailing: AppLabel("⌘ K", font: AppFont.regular(13), color: { $0.mutedText }))
    super.init(frame: .zero)
    error.isHidden = true
    field.setAccessibilityIdentifier("bible-search")
    field.onChange = { [weak self] query in self?.search(query) }
    field.onSubmit = { [weak self] _ in self?.open() }
    field.onKey = { [weak self] event in
      guard event.keyCode == KeyCode.escape, KeyboardState.hasNoModifier(event) else { return false }
      self?.leave()
      return true
    }
    _ = pin(stretchedColumn([box, error], spacing: 4))
  }

  public required init?(coder: NSCoder) { nil }

  public var field: AppTextField { box.field }

  private func open() {
    guard let reference = BibleReference.parse(field.text, context.bible.state.books) else { return openFirstMatch() }
    leave()
    _ = context.bible.openChapter(reference.book, reference.chapter, verse: reference.verse)
  }

  private func openFirstMatch() {
    context.bibleMatches.current().onValue { [weak self] matches in
      guard let self = self else { return }
      guard let first = matches?.shown.first else {
        self.error.isHidden = false
        NSAccessibility.post(
          element: self.error, notification: .announcementRequested,
          userInfo: [.announcement: self.error.stringValue, .priority: NSAccessibilityPriorityLevel.high.rawValue])
        return
      }
      self.window?.makeFirstResponder(nil)
      _ = self.context.bible.openMatch(first)
    }
  }

  private func search(_ query: String) {
    error.isHidden = true
    context.queries.search(.bible, query)
    if context.bibleMatches.words == nil {
      context.bible.showChapter()
    } else {
      context.workspace.close()
    }
  }

  private func leave() {
    field.text = ""
    search("")
    window?.makeFirstResponder(nil)
  }
}

public final class VerseMatchTile: LiveView {
  private let citation = AppLabel("", font: AppFont.regular(14), color: { $0.accent })
  private let text = AppLabel("", font: AppFont.regular(14), lines: 3)
  private let project = AppButton("", kind: .icon, icon: .live)
  private var onOpen: (() -> Void)?

  public override init(frame: NSRect = .zero) {
    super.init(frame: frame)
    project.toolTip = "Proyectar este versículo"
    project.setAccessibilityLabel("Proyectar este versículo")
    project.refusesFirstResponder = true
    project.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.iconSize = 20
      look.height = 32
      look.minWidth = 32
      return look
    }
    let texts = column([citation, text], spacing: 2)
    _ = pin(row([texts, spacer(), project], spacing: Spacing.small), Insets(top: 8, left: Spacing.small, bottom: 8, right: 4))
    setAccessibilityElement(true)
    setAccessibilityRole(.button)
  }

  public required init?(coder: NSCoder) { nil }

  public func show(_ match: VerseMatch, context: AppContext) {
    citation.setText(match.citation)
    text.setText(match.verse.text)
    setAccessibilityLabel("\(match.citation), \(match.verse.text)")
    project.onPress = { [weak context] in _ = context?.bible.projectMatch(match) }
    onOpen = { [weak context] in _ = context?.bible.openMatch(match) }
  }

  public override func mouseDown(with event: NSEvent) {}

  public override func mouseUp(with event: NSEvent) {
    if bounds.contains(convert(event.locationInWindow, from: nil)) { onOpen?() }
  }

  public override func accessibilityPerformPress() -> Bool {
    onOpen?()
    return true
  }
}

public final class BibleLibraryView: LiveView {
  private let screen: Screen
  private let search: BibleSearchField
  private let toolbar = FlippedView()
  private let back: AppButton
  private let books: AppButton
  private let failureRow = FlippedView()
  private let failureText = AppLabel("", font: AppFont.body, color: { $0.mutedText }, lines: 0)
  private let body = FlippedView()
  private let versionsHolder = FlippedView()
  private let loading = LoadingLine()
  private let label = AppLabel.overline("")
  private let emptyText = AppLabel("No hay versiones de la Biblia disponibles.", font: AppFont.body)
  private let table: MarkableTable
  private let results = FlippedView()
  private var reader: ChapterReaderView?
  private var matches: [VerseMatch] = []
  private var shownVersions: ([BibleVersion], BibleVersion?)?

  public init(screen: Screen) {
    self.screen = screen
    let context = screen.context
    search = BibleSearchField(context: context)
    back = AppButton("Resultados", kind: .outlined, icon: .left) { [weak context] in context?.workspace.close() }
    books = AppButton("Libros y capítulos", kind: .outlined, icon: .book) { [weak context] in context?.prompts?.showBookPicker() }
    var tableRow: ((Int, NSView?) -> NSView)?
    table = MarkableTable(marks: context.marks) { index, reused in tableRow?(index, reused) ?? NSView() }
    super.init(frame: .zero)
    tableRow = { [weak self] index, reused in self?.tile(index, reused) ?? NSView() }
    table.searchField = search.field
    _ = toolbar.pin(row([search, back, books], spacing: Spacing.small, alignment: .top), Insets.all(Spacing.medium))
    toolbar.translatesAutoresizingMaskIntoConstraints = false
    let retry = AppButton("Reintentar", kind: .outlined) { [weak context] in _ = context?.bible.reload() }
    failureRow.translatesAutoresizingMaskIntoConstraints = false
    _ = failureRow.pin(row([failureText, retry], spacing: Spacing.medium), Insets.all(Spacing.medium))
    body.translatesAutoresizingMaskIntoConstraints = false
    versionsHolder.translatesAutoresizingMaskIntoConstraints = false
    let header = FlippedView()
    header.translatesAutoresizingMaskIntoConstraints = false
    let loadingBox = FlippedView()
    loadingBox.translatesAutoresizingMaskIntoConstraints = false
    _ = loadingBox.pin(loading, Insets.all(Spacing.medium))
    let labelBox = FlippedView()
    labelBox.translatesAutoresizingMaskIntoConstraints = false
    _ = labelBox.pin(label, Insets.symmetric(horizontal: 0, vertical: Spacing.medium))
    _ = header.pin(stretchedColumn([versionsHolder, loadingBox, labelBox, emptyText]), Insets(top: Spacing.medium, left: Spacing.medium, bottom: 0, right: Spacing.medium))
    results.translatesAutoresizingMaskIntoConstraints = false
    _ = results.pin(stretchedColumn([header, table]))
    _ = pin(stretchedColumn([toolbar, failureRow, BoxView { BoxLook(fill: $0.border) }.fixed(height: 1), body]))
    let refresh: () -> Void = { [weak self] in self?.refresh() }
    onChange(context.bible.store, refresh)
    onChange(context.workspace.store, refresh)
    onChange(context.bibleMatches.store, refresh)
    onChange(context.queries.store(.bible), refresh)
    refresh()
  }

  public required init?(coder: NSCoder) { nil }

  public var searchField: AppTextField { search.field }

  private func refresh() {
    let context = screen.context
    let state = context.bible.state
    let isOpen = context.workspace.state.content != nil
    let chapter = isOpen ? state.chapter : nil
    let words = context.bibleMatches.words
    toolbar.isHidden = state.version == nil
    back.isHidden = !(chapter != nil && words != nil)
    books.setTitle("\(state.chapter?.title ?? "Libros y capítulos")  ⌘ L")
    books.setAccessibilityLabel(state.chapter?.title ?? "Libros y capítulos")
    failureText.setText(state.failure.map(bibleFailureText) ?? "")
    failureRow.isHidden = state.failure == nil
    if let chapter = chapter {
      showReader(chapter)
      table.show([], count: 0, query: words ?? "")
      return
    }
    showResults(state)
    let found = context.bibleMatches.state
    matches = found?.shown ?? []
    let items = matches.map { match in
      Markable(id: match.citation, onOpen: { [weak self, weak context] in
        self?.window?.makeFirstResponder(nil)
        _ = context?.bible.openMatch(match)
      })
    }
    label.setText(found.map(bibleMatchesLabel) ?? "")
    label.superview?.isHidden = found == nil
    table.show(items, count: matches.count, query: words ?? "")
  }

  private func showReader(_ chapter: BibleChapter) {
    guard reader == nil else { return }
    body.removeAllSubviews()
    let view = ChapterReaderView(context: screen.context)
    reader = view
    _ = body.pin(view)
  }

  private func showResults(_ state: BibleState) {
    if reader != nil || results.superview == nil {
      reader = nil
      body.removeAllSubviews()
      _ = body.pin(results)
    }
    loading.isLoading = state.isLoading
    loading.superview?.isHidden = !state.isLoading
    emptyText.isHidden = !(!state.isLoading && state.failure == nil && state.versions.isEmpty)
    if let shown = shownVersions, shown.0 == state.versions, shown.1 == state.version { return }
    shownVersions = (state.versions, state.version)
    versionsHolder.removeAllSubviews()
    _ = versionsHolder.pin(
      VersionChoicesView(versions: state.versions, current: state.version) { [weak context = screen.context] version in
        context?.useBibleVersion(version)
      })
  }

  private func tile(_ index: Int, _ reused: NSView?) -> NSView {
    let view = (reused as? VerseMatchTile) ?? VerseMatchTile()
    guard index < matches.count else { return view }
    view.show(matches[index], context: screen.context)
    return view
  }
}
