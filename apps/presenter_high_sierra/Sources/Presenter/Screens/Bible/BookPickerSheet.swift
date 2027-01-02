import AppKit
import Core

public final class BookPickerSheet: PaletteWindow {
  private let context: AppContext
  private let passageLabel: String?
  private let finder: VerseFinder
  private let shown: BibleChapter?
  private let finish: (ProjectableContent?) -> Void
  private var version: BibleVersion?
  private var books: [BibleBook]
  private var book: BibleBook?
  private var search: BookSearch
  private var marked: Int?
  private var verse: Int?
  private var isFiltered = false
  private var isFindingVerses = false
  private var lastOpening = 0
  private var lastVersion = 0
  private var problem: String?
  private var passage: PassageSelection?
  private var isClosed = false

  private let field = AppTextField(placeholder: "")
  private let fieldBox: FieldBox
  private let problemLabel = AppLabel("", font: AppFont.regular(12), color: { $0.danger }, lines: 2)
  private let bookList: BookListView
  private let leadingHolder = FlippedView()
  private let titleLabel = AppLabel("", font: AppFont.regular(24))
  private let subtitleLabel = AppLabel("", font: AppFont.body, color: { $0.mutedText })
  private let versionsHolder = FlippedView()
  private let contentHolder = FlippedView()
  private let footerHolder = FlippedView()
  private let chapterGrid = ChapterGridView()
  private let matchesView: PassageMatchesView
  private let passageText = PassageTextView()
  private let waiting = LoadingLine()
  private var footer: PassageFooter?
  private var shownContent: NSView?

  public init(context: AppContext, passageLabel: String?, finish: @escaping (ProjectableContent?) -> Void) {
    self.context = context
    self.passageLabel = passageLabel
    self.finish = finish
    let state = context.bible.state
    version = state.version
    books = state.books
    shown = state.chapter
    finder = VerseFinder(source: context.bible.source)
    search = BookSearch(books: state.books)
    fieldBox = FieldBox(
      field, isTall: passageLabel != nil, leading: IconView(.search, size: 20, color: { $0.mutedText }),
      trailing: passageLabel == nil ? AppLabel("⌘ K", font: AppFont.regular(13), color: { $0.mutedText }) : nil)
    var selectBook: ((BibleBook) -> Void)?
    bookList = BookListView { selectBook?($0) }
    var openMatch: ((Int) -> Void)?
    matchesView = PassageMatchesView { openMatch?($0) }
    super.init(contentRect: NSRect(x: 0, y: 0, width: 800, height: 700), styleMask: [.titled], backing: .buffered, defer: true)
    selectBook = { [weak self] book in self?.select(book) }
    openMatch = { [weak self] index in self?.openMatch(index) }
    book = initialBook
    marked = firstMarkOf(book)
    finder.onChange = { [weak self] in self?.refresh() }
    field.placeholder = passageLabel != nil ? "Juan 3 16 o palabras" : "Buscar libro"
    field.setAccessibilityIdentifier("book-search")
    field.onChange = { [weak self] text in self?.filter(text) }
    field.onSubmit = { [weak self] _ in self?.openMarked() }
    passageText.onChange = { [weak self] selection in self?.choose(selection) }
    passageText.onConfirm = { [weak self] in self?.confirm() }
    build()
    refresh()
  }

  private var choosesPassage: Bool { passageLabel != nil }
  private var hasNoBook: Bool { isFiltered && search.books.isEmpty }
  private var listsEveryBook: Bool { choosesPassage && hasNoBook }
  private var hasMatches: Bool { !finder.matches.shown.isEmpty }
  private var showsMatches: Bool { isFindingVerses && passage == nil && hasMatches }
  private var isWaitingForMatches: Bool { isFindingVerses && hasNoBook && finder.isSearching }
  private var isUnknown: Bool { isFindingVerses && hasNoBook && !finder.isSearching && !hasMatches }
  private var initialBook: BibleBook? { bookWith(shown?.book.id) ?? books.first }

  public func present(over parent: NSWindow?) {
    usePalette((parent as? PaletteHost)?.palette ?? .dark)
    if let parent = parent { parent.beginSheet(self) { _ in } } else { makeKeyAndOrderFront(nil) }
    _ = makeFirstResponder(field)
  }

  private func close(with result: ProjectableContent?) {
    guard !isClosed else { return }
    isClosed = true
    if let parent = sheetParent { parent.endSheet(self) } else { orderOut(nil) }
    finish(result)
  }

  public override func cancelOperation(_ sender: Any?) { close(with: nil) }

  private func build() {
    let root = QuestionRoot()
    let side = BoxView { BoxLook(fill: $0.raised) }
    let fieldColumn = stretchedColumn([fieldBox, problemLabel], spacing: 4)
    let fieldHolder = FlippedView()
    fieldHolder.translatesAutoresizingMaskIntoConstraints = false
    _ = fieldHolder.pin(fieldColumn, Insets(top: Spacing.large, left: Spacing.large, bottom: Spacing.medium, right: Spacing.large))
    _ = side.pin(stretchedColumn([fieldHolder, bookList]))
    let close = AppButton("", kind: .icon, icon: .close) { [weak self] in self?.close(with: nil) }
    close.toolTip = "Cerrar"
    close.setAccessibilityLabel("Cerrar")
    leadingHolder.translatesAutoresizingMaskIntoConstraints = false
    let heading = column([titleLabel, subtitleLabel], spacing: 0)
    heading.setContentHuggingPriority(.defaultLow, for: .horizontal)
    let header = row([leadingHolder, heading, spacer(), close], spacing: 0)
    versionsHolder.translatesAutoresizingMaskIntoConstraints = false
    versionsHolder.isHidden = !choosesPassage
    contentHolder.translatesAutoresizingMaskIntoConstraints = false
    footerHolder.translatesAutoresizingMaskIntoConstraints = false
    let main = FlippedView()
    main.translatesAutoresizingMaskIntoConstraints = false
    _ = main.pin(
      stretchedColumn([header, versionsHolder, contentHolder, footerHolder], spacing: Spacing.medium),
      Insets(top: Spacing.large, left: Spacing.large, bottom: 0, right: Spacing.large))
    root.addSubview(side)
    root.addSubview(main)
    NSLayoutConstraint.activate([
      root.widthAnchor.constraint(equalToConstant: 800), root.heightAnchor.constraint(equalToConstant: 700),
      side.leadingAnchor.constraint(equalTo: root.leadingAnchor), side.topAnchor.constraint(equalTo: root.topAnchor),
      side.bottomAnchor.constraint(equalTo: root.bottomAnchor), side.widthAnchor.constraint(equalToConstant: 280),
      main.leadingAnchor.constraint(equalTo: side.trailingAnchor), main.trailingAnchor.constraint(equalTo: root.trailingAnchor),
      main.topAnchor.constraint(equalTo: root.topAnchor), main.bottomAnchor.constraint(equalTo: root.bottomAnchor),
    ])
    if choosesPassage { showVersions() }
    if let label = passageLabel {
      let made = PassageFooter(confirmLabel: label) { [weak self] in self?.confirm() }
      footer = made
      _ = footerHolder.pin(made)
    }
    contentView = root
  }

  private func showVersions() {
    versionsHolder.removeAllSubviews()
    _ = versionsHolder.pin(
      VersionChoicesView(versions: context.bible.state.versions, current: version) { [weak self] chosen in self?.useVersion(chosen) })
  }

  private func refresh() {
    titleLabel.setText(showsMatches ? "Resultados" : passage?.chapter.title ?? book?.name ?? "Libros")
    let subtitle = subtitleText
    subtitleLabel.setText(subtitle ?? "")
    subtitleLabel.isHidden = subtitle == nil
    let shownProblem = problem ?? (isUnknown ? "No encuentro esa cita ni esas palabras." : nil)
    problemLabel.setText(shownProblem ?? "")
    problemLabel.isHidden = shownProblem == nil
    fieldBox.hasError = shownProblem != nil
    bookList.show(books: listsEveryBook ? books : search.books, selected: book, isFiltered: isFiltered && !listsEveryBook)
    showLeading()
    showContent()
    footerHolder.isHidden = passage == nil || passageLabel == nil
    if let passage = passage { footer?.show(passage) }
  }

  private var subtitleText: String? {
    guard choosesPassage else { return nil }
    if showsMatches { return bibleMatchesLabel(finder.matches) }
    if passage != nil { return "Arrastra para marcar varios. Doble clic para usarlos." }
    return book == nil ? nil : "Elige un capítulo."
  }

  private func showLeading() {
    leadingHolder.removeAllSubviews()
    var button: AppButton?
    if hasMatches && !showsMatches && (isFindingVerses || passage == nil) {
      button = AppButton("Resultados", kind: .outlined, icon: .left) { [weak self] in self?.returnToMatches() }
      button?.setAccessibilityIdentifier("passage-results")
    } else if passage != nil {
      button = AppButton("Capítulos", kind: .outlined, icon: .left) { [weak self] in self?.returnToChapters() }
      button?.setAccessibilityIdentifier("passage-chapters")
    }
    leadingHolder.isHidden = button == nil
    if let button = button { _ = leadingHolder.pin(button, Insets(top: 0, left: 0, bottom: 0, right: Spacing.medium)) }
  }

  private func showContent() {
    let next: NSView?
    if let passage = passage {
      passageText.show(passage)
      next = passageText
    } else if showsMatches {
      matchesView.show(finder.matches.shown, marked: finder.marked)
      next = matchesView
    } else if isWaitingForMatches {
      waiting.isLoading = true
      next = waiting
    } else if let book = book {
      chapterGrid.show(book: book, shownNumber: book.id == shown?.book.id ? shown?.number : nil, markedNumber: marked) {
        [weak self] number in self?.open(book, number)
      }
      next = chapterGrid
    } else {
      next = nil
    }
    guard next !== shownContent else { return }
    shownContent?.removeFromSuperview()
    shownContent = next
    if next !== waiting { waiting.isLoading = false }
    guard let view = next else { return }
    if view === waiting {
      contentHolder.addSubview(view)
      NSLayoutConstraint.activate([
        view.topAnchor.constraint(equalTo: contentHolder.topAnchor),
        view.leadingAnchor.constraint(equalTo: contentHolder.leadingAnchor),
        view.trailingAnchor.constraint(equalTo: contentHolder.trailingAnchor),
      ])
    } else {
      _ = contentHolder.pin(view)
    }
  }

  private var versesHaveFocus: Bool { firstResponder === passageText.focusTarget }

  private func pressEnter() {
    guard let passage = passage else { return openMarked() }
    if versesHaveFocus { choose(passage.choosing(passage.markedVerse)) }
  }

  private func choose(_ next: PassageSelection) {
    passage = next
    refresh()
    _ = makeFirstResponder(passageText.focusTarget)
  }

  private func moveVerse(_ step: Int) {
    passage = passage?.movingMark(step.signum())
    refresh()
  }

  private func returnToChapters() {
    passage = nil
    refresh()
    _ = makeFirstResponder(field)
  }

  private func returnToMatches() {
    lastOpening += 1
    passage = nil
    problem = nil
    isFindingVerses = true
    book = search.books.first
    refresh()
    _ = makeFirstResponder(field)
  }

  private func confirm() {
    guard let reference = passage?.reference else { return }
    close(with: reference)
  }

  private func write() {
    _ = makeFirstResponder(field)
    field.currentEditor()?.selectAll(nil)
  }

  private func filter(_ text: String) {
    let next = BookSearch.of(text, books)
    let filtered = !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    let chosen = filtered ? next.books.first : initialBook
    let written = chosen == nil || next.numbers.isEmpty ? nil : chosen.flatMap { next.referenceTo($0) }
    lastOpening += 1
    passage = nil
    search = next
    isFindingVerses = choosesPassage && filtered
    isFiltered = filtered
    book = chosen
    marked = next.numbers.isEmpty ? firstMarkOf(chosen) : written?.chapter
    verse = written?.verse
    problem = next.books.isEmpty && !choosesPassage ? "No encuentro ese libro." : nil
    refresh()
    findVerses()
  }

  private func findVerses() {
    let words = choosesPassage ? bibleWordsOf(field.text, books) : nil
    guard let version = version, let query = words else { return finder.clear() }
    finder.find(version, query, marksFirst: hasNoBook)
  }

  private func bookWith(_ id: String?) -> BibleBook? { books.first { $0.id == id } }

  private func firstMarkOf(_ chosen: BibleBook?) -> Int {
    if let shown = shown, shown.book.id == chosen?.id { return shown.number }
    return 1
  }

  private func select(_ chosen: BibleBook) {
    lastOpening += 1
    isFindingVerses = false
    passage = nil
    book = chosen
    marked = firstMarkOf(chosen)
    verse = nil
    problem = nil
    refresh()
  }

  private func moveBook(_ step: Int) {
    guard let current = book, let index = search.books.firstIndex(of: current) else { return }
    let next = index + step
    guard next >= 0, next < search.books.count else { return }
    select(search.books[next])
  }

  private func moveChapter(_ step: Int) {
    guard let current = book else { return }
    let next = marked.map { $0 + step } ?? 1
    guard next >= 1, next <= current.chapterCount else { return }
    lastOpening += 1
    isFindingVerses = false
    passage = nil
    marked = next
    verse = nil
    problem = nil
    refresh()
  }

  private func openMarked() {
    let go = { [weak self] in
      guard let self = self, !self.isClosed else { return }
      if self.isFindingVerses, let match = self.finder.marked { return self.openMatch(match) }
      guard let current = self.book else { return }
      if let number = self.marked { return self.open(current, number, verse: self.verse) }
      self.problem =
        current.chapterCount == 1 ? "\(current.name) tiene 1 capítulo." : "\(current.name) tiene \(current.chapterCount) capítulos."
      self.refresh()
    }
    if isWaitingForMatches { finder.settled.onValue { go() } } else { go() }
  }

  private func open(_ chosen: BibleBook, _ chapter: Int, verse: Int? = nil) {
    if choosesPassage {
      showVerses(chosen, chapter, verse).onValue { [weak self] isShown in
        guard isShown, let self = self else { return }
        self.isFindingVerses = false
        self.refresh()
      }
      return
    }
    close(with: nil)
    _ = context.bible.openChapter(chosen, chapter, verse: verse)
  }

  private func openMatch(_ index: Int) {
    guard index < finder.matches.shown.count else { return }
    let match = finder.matches.shown[index]
    finder.mark(index)
    _ = showVerses(match.book, match.chapter, match.verse.verse)
  }

  private func showVerses(_ chosen: BibleBook, _ number: Int, _ wanted: Int?) -> Deferred<Bool> {
    guard let version = version else { return .value(false) }
    lastVersion += 1
    lastOpening += 1
    let opening = lastOpening
    return context.bible.source.chapter(version, chosen, number).map { [weak self] result -> Bool in
      guard let self = self, !self.isClosed, opening == self.lastOpening else { return false }
      switch result {
      case .success(let chapter):
        let selection = PassageSelection(chapter)
        self.book = chosen
        self.marked = number
        self.problem = nil
        self.passage = wanted.map { selection.choosing($0) } ?? selection
        self.refresh()
        DispatchQueue.main.async { [weak self] in
          guard let self = self, !self.isClosed else { return }
          _ = self.makeFirstResponder(self.passageText.focusTarget)
        }
        return true
      case .failure(let reason):
        self.problem = bibleFailureText(reason)
        self.refresh()
        return false
      }
    }
  }

  private func useVersion(_ chosen: BibleVersion) {
    guard chosen != version else { return }
    let source = context.bible.source
    lastVersion += 1
    let request = lastVersion
    let shownChapter = passage?.chapter
    source.books(chosen).onValue { [weak self] result in
      guard let self = self, !self.isClosed, request == self.lastVersion else { return }
      switch result {
      case .failure(let reason):
        self.problem = bibleFailureText(reason)
        self.refresh()
      case .success(let found):
        guard let shownChapter = shownChapter else { return self.applyVersion(chosen, found, nil) }
        guard let same = found.first(where: { $0.id == shownChapter.book.id }) else {
          self.problem = bibleFailureText(.unavailable)
          return self.refresh()
        }
        source.chapter(chosen, same, shownChapter.number).onValue { [weak self] chapter in
          guard let self = self, !self.isClosed, request == self.lastVersion else { return }
          switch chapter {
          case .failure(let reason):
            self.problem = bibleFailureText(reason)
            self.refresh()
          case .success(let next): self.applyVersion(chosen, found, next)
          }
        }
      }
    }
  }

  private func applyVersion(_ chosen: BibleVersion, _ found: [BibleBook], _ chapter: BibleChapter?) {
    lastOpening += 1
    version = chosen
    books = found
    search = BookSearch.of(field.text, found)
    book = bookWith(book?.id)
    passage = chapter.flatMap { next in passage?.movedTo(next) }
    problem = nil
    showVersions()
    refresh()
    findVerses()
  }

  public override func sendEvent(_ event: NSEvent) {
    if event.type == .keyDown, handle(event) { return }
    super.sendEvent(event)
  }

  private func handle(_ event: NSEvent) -> Bool {
    let key = event.keyCode
    if key == KeyCode.escape && KeyboardState.hasNoModifier(event) {
      close(with: nil)
      return true
    }
    guard let action = actionFor(event) else { return false }
    action()
    return true
  }

  private func actionFor(_ event: NSEvent) -> (() -> Void)? {
    let key = event.keyCode
    let columns = ChapterGridView.columns
    let step: Int?
    switch key {
    case KeyCode.right: step = 1
    case KeyCode.left: step = -1
    case KeyCode.down: step = columns
    case KeyCode.up: step = -columns
    default: step = nil
    }
    let isEnter = key == KeyCode.enter || key == KeyCode.numpadEnter
    if KeyboardState.hasOnlyOption(event) {
      return step.map { value in { [weak self] in self?.moveChapter(value) } }
    }
    if KeyboardState.hasOnlyCommand(event) {
      if showsMatches && key == KeyCode.down { return { [weak self] in self?.finder.moveMark(1) } }
      if showsMatches && key == KeyCode.up { return { [weak self] in self?.finder.moveMark(-1) } }
      if event.charactersIgnoringModifiers?.lowercased() == "k" { return { [weak self] in self?.write() } }
      if isEnter && passage != nil { return { [weak self] in self?.confirm() } }
      return nil
    }
    guard KeyboardState.hasNoModifier(event) else { return nil }
    if passage != nil && versesHaveFocus, let value = step { return { [weak self] in self?.moveVerse(value) } }
    let moveBook: (Int) -> Void = { [weak self] value in
      guard let self = self else { return }
      if self.showsMatches && self.hasNoBook { self.finder.moveMark(value) } else { self.moveBook(value) }
    }
    if key == KeyCode.down { return { moveBook(1) } }
    if key == KeyCode.up { return { moveBook(-1) } }
    let isFreshEnter = !event.isARepeat && KeyboardState.focusedField(in: self) == nil && !KeyboardState.isButtonFocused(in: self)
    if isEnter && isFreshEnter { return { [weak self] in self?.pressEnter() } }
    return nil
  }
}
