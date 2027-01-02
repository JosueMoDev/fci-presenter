import Core
import Foundation

public final class VerseFocusController {
  public let store = Store<Int?>(nil)

  public init() {}

  public var state: Int? { store.value }

  public func focus(_ part: VerseText) { if state != part.verse { store.set(part.verse) } }

  public func clear() { if state != nil { store.set(nil) } }
}

public final class BibleController {
  private static let firstBookId = "GEN"

  public let store = Store(BibleState(isLoading: true))
  public let source: BibleProvider
  public let focus: VerseFocusController
  private let settings: SettingsController
  private let workspace: WorkspaceController
  private let projection: ProjectionController
  private var lastRequest = 0
  public private(set) var ready: Deferred<Void> = .value(())

  public init(
    source: BibleProvider, focus: VerseFocusController, settings: SettingsController, workspace: WorkspaceController,
    projection: ProjectionController
  ) {
    self.source = source
    self.focus = focus
    self.settings = settings
    self.workspace = workspace
    self.projection = projection
    ready = start()
  }

  public var state: BibleState { store.value }

  private func set(_ next: BibleState) { store.set(next) }

  @discardableResult
  public func reload() -> Deferred<Void> {
    ready = state.chapter == nil ? start() : reopen().ignoringValue()
    return ready
  }

  public func showChapter() {
    guard let chapter = state.chapter else { return }
    workspace.open(chapter.toProjectable())
  }

  public func useVersion(_ version: BibleVersion) -> Deferred<Bool> {
    let isReading = workspace.state.content?.origin.module == BibleChapter.module
    let range = state.chapter?.liveRangeIn(projection.state.liveContent)
    return reopen(version).map { [weak self] isOpen in
      guard let self = self else { return false }
      return !isOpen || !isReading || self.refreshLive(range)
    }
  }

  @discardableResult
  public func readIn(_ versionId: String) -> Deferred<Void> {
    guard let version = state.versions.first(where: { $0.id == versionId }) else { return .value(()) }
    return reopen(version, .bible).ignoringValue()
  }

  @discardableResult
  public func openChapter(_ book: BibleBook, _ number: Int, verse: Int? = nil) -> Deferred<Void> {
    openReady(book, number, verse.map { VerseSelection(first: $0, last: $0) }, begin(), from: workspace.state.section)
  }

  @discardableResult
  public func openMatch(_ match: VerseMatch) -> Deferred<Void> {
    openChapter(match.book, match.chapter, verse: match.verse.verse)
  }

  @discardableResult
  public func projectMatch(_ match: VerseMatch) -> Deferred<Void> {
    openMatch(match).map { [weak self] _ in
      guard let self = self else { return }
      let shown = self.state.chapter
      let isOpen = shown?.book.id == match.book.id && shown?.number == match.chapter
      if isOpen && self.state.failure == nil { self.project(match.verse.verse) }
    }
  }

  public func openVerse(_ id: VerseId) -> Deferred<Void> {
    let from = workspace.state.section
    return ready.then { [weak self] _ -> Deferred<Void> in
      guard let self = self else { return .value(()) }
      return self.state.versions.isEmpty ? self.reload() : .value(())
    }.then { [weak self] _ -> Deferred<Void> in
      guard let self = self, !self.state.versions.isEmpty else { return .value(()) }
      guard let version = self.state.versions.first(where: { $0.id == id.versionId }) else {
        self.set(self.state.failed(.versionNotFound))
        return .value(())
      }
      let next = self.begin()
      let loading: Deferred<Bool> = version != self.state.version ? self.loadVersion(version, next) : .value(true)
      return loading.then { [weak self] isLoaded -> Deferred<Void> in
        guard let self = self, isLoaded else { return .value(()) }
        guard let book = self.bookWith(id.bookId) else {
          self.set(self.state.failed(.unavailable))
          return .value(())
        }
        return self.openReady(
          book, id.chapter, VerseSelection(first: id.verse, last: id.lastVerse), next, from: from, passage: id)
      }
    }
  }

  @discardableResult
  public func openNeighbor(_ step: Int) -> Deferred<Void> {
    guard let shown = state.chapter, let target = neighborOf(shown, step) else { return .value(()) }
    return openChapter(target.book, target.number)
  }

  public func neighborOf(_ shown: BibleChapter, _ step: Int) -> (book: BibleBook, number: Int)? {
    let number = shown.number + step
    if number >= 1 && number <= shown.book.chapterCount { return (shown.book, number) }
    let books = state.books
    guard let position = books.firstIndex(where: { $0.id == shown.book.id }) else { return nil }
    let index = position + step
    guard index >= 0, index < books.count else { return nil }
    let book = books[index]
    return (book, step > 0 ? 1 : book.chapterCount)
  }

  @discardableResult
  public func returnToStart() -> Deferred<Void> {
    focus.clear()
    let isReading = workspace.state.opened[.bible] != nil
    return openFirstChapter(begin(), isReading: isReading).map { [weak self] isOpen in
      guard let self = self, isOpen else { return }
      self.set(self.state.reopened())
    }
  }

  public func select(_ verse: Int) {
    guard let part = state.chapter?.verseWith(verse) else { return }
    set(state.withSelected(VerseSelection(first: part.verse, last: part.lastVerse)))
  }

  public func project(_ verse: Int) {
    let range = rangeWith(verse)
    let content = range.map { state.chapter?.passageContent($0) } ?? state.chapter?.toProjectable()
    guard let found = content, let fragment = found.fragments.first(where: { $0.id == BibleChapter.fragmentId(verse) })
    else { return }
    if range == nil { select(verse) }
    focus.clear()
    projection.project(found, fragment)
  }

  public func projectFocused(step: Int = 0) {
    guard let before = focus.state else { return }
    let range = rangeWith(before)
    if step != 0 { moveFocus(step) }
    guard let focused = focus.state else { return }
    let leavesRange = range.map { !$0.covers(focused) } ?? false
    if let part = state.chapter?.verseWith(leavesRange ? before : focused) { project(part.verse) }
  }

  public func releaseRange() -> Bool {
    let live = liveRange
    guard let range = live ?? openedRange else { return false }
    if live != nil { _ = refreshLive(nil) }
    select(focus.state ?? liveVerse ?? range.verse)
    return true
  }

  public func moveFocus(_ step: Int) {
    let verses = state.chapter?.verses ?? []
    guard !verses.isEmpty else { return }
    let origin = focus.state ?? liveVerse
    let index = origin.flatMap { number in verses.firstIndex { $0.covers(number) } }
    let next = index.map { min(max($0 + step, 0), verses.count - 1) } ?? 0
    focus.focus(verses[next])
  }

  private var openedRange: VerseId? {
    guard let passage = state.passage, state.chapter?.hasSeveral(passage) ?? false else { return nil }
    return passage
  }

  private func rangeWith(_ verse: Int) -> VerseId? {
    [liveRange, openedRange].compactMap { $0 }.first { $0.covers(verse) }
  }

  private var liveRange: VerseId? {
    let chapter = state.chapter
    let live = projection.state.liveContent
    guard let shown = chapter, live?.origin == shown.toProjectable().origin else { return nil }
    return shown.liveRangeIn(live)
  }

  private var liveVerse: Int? {
    let live = projection.state
    guard let content = live.liveContent, state.chapter?.isSameReadingAs(content.origin) ?? false,
      let fragment = live.liveFragment
    else { return nil }
    return BibleChapter.verseOf(fragment)
  }

  private func openReady(
    _ book: BibleBook, _ number: Int, _ selection: VerseSelection?, _ request: Int, from: LibrarySection, passage: VerseId? = nil
  ) -> Deferred<Void> {
    focus.clear()
    return loadChapter(book, number, selection, request, from: from, passage: passage).map { [weak self] isOpen in
      if isOpen { self?.focusOpened(selection?.first) }
    }
  }

  private func focusOpened(_ requested: Int?) {
    guard let chapter = state.chapter else { return }
    let live = liveVerse
    if requested == nil && live != nil { return }
    let part = requested.flatMap { chapter.verseWith($0) } ?? chapter.verses.first
    guard let chosen = part else { return }
    if let live = live, chosen.covers(live) { return }
    focus.focus(chosen)
  }

  private func start() -> Deferred<Void> {
    let request = begin()
    return settings.ready.then { [weak self] _ -> Deferred<Void> in
      guard let self = self, self.isCurrent(request) else { return .value(()) }
      return self.wait(self.source.versions(), request).then { [weak self] versions -> Deferred<Void> in
        guard let self = self, let versions = versions else { return .value(()) }
        self.set(self.state.loaded(versions))
        return self.openFirstOf(self.defaultFirst(versions), request)
      }
    }
  }

  private func openFirstOf(_ versions: [BibleVersion], _ request: Int) -> Deferred<Void> {
    guard let version = versions.first else { return .value(()) }
    return loadVersion(version, request).then { [weak self] isLoaded -> Deferred<Bool> in
      guard let self = self, isLoaded else { return .value(false) }
      return self.openFirstChapter(request)
    }.then { [weak self] isOpen -> Deferred<Void> in
      guard let self = self, !isOpen, self.isCurrent(request) else { return .value(()) }
      return self.openFirstOf(Array(versions.dropFirst()), request)
    }
  }

  private func defaultFirst(_ versions: [BibleVersion]) -> [BibleVersion] {
    var preferred: [String] = []
    for id in [settings.state.versionId, BibleVersion.defaultId] where !preferred.contains(id) { preferred.append(id) }
    return preferred.flatMap { id in versions.filter { $0.id == id } } + versions.filter { !preferred.contains($0.id) }
  }

  private func openFirstChapter(_ request: Int, isReading: Bool = true) -> Deferred<Bool> {
    guard let book = bookWith(BibleController.firstBookId) else { return .value(false) }
    return loadChapter(book, 1, nil, request, from: .bible, isReading: isReading)
  }

  private func reopen(_ other: BibleVersion? = nil, _ section: LibrarySection? = nil) -> Deferred<Bool> {
    guard let version = other ?? state.version else { return .value(false) }
    let request = begin()
    let current = workspace.state
    let from = section ?? current.section
    return loadVersion(version, request).then { [weak self] isLoaded -> Deferred<Bool> in
      guard let self = self, isLoaded, let shown = self.state.chapter, let book = self.bookWith(shown.book.id) else {
        return .value(false)
      }
      return self.loadChapter(
        book, shown.number, self.state.selection, request, from: from, isReading: current.opened[from]?.origin.module
          == BibleChapter.module, passage: self.state.passage)
    }
  }

  private func refreshLive(_ range: VerseId?) -> Bool {
    let live = projection.state
    guard let chapter = state.chapter, let content = live.liveContent, let fragment = live.liveFragment else { return true }
    guard chapter.isSameReadingAs(content.origin) else { return true }
    guard let verse = BibleChapter.verseOf(fragment), let found = chapter.verseWith(verse) else { return false }
    projection.replace(
      range.map { chapter.passageContent($0) } ?? chapter.toProjectable(), BibleChapter.fragmentId(found.verse))
    return true
  }

  private func loadVersion(_ version: BibleVersion, _ request: Int) -> Deferred<Bool> {
    wait(source.books(version), request).map { [weak self] books in
      guard let self = self, let books = books else { return false }
      self.set(self.state.withVersion(version, books))
      return true
    }
  }

  private func loadChapter(
    _ book: BibleBook, _ number: Int, _ selection: VerseSelection?, _ request: Int, from: LibrarySection,
    isReading: Bool = true, passage: VerseId? = nil
  ) -> Deferred<Bool> {
    guard let version = state.version else { return .value(false) }
    let openBefore = workspace.state.opened[from]
    return wait(source.chapter(version, book, number), request).map { [weak self] chapter in
      guard let self = self, let chapter = chapter else { return false }
      self.set(self.state.withChapter(chapter, selection, passage: passage))
      let isUntouched = self.workspace.state.opened[from] == openBefore
      self.workspace.openChapter(chapter.toProjectable(), from: from, isRevealed: isReading && isUntouched)
      return true
    }
  }

  private func wait<Value>(_ response: Deferred<Result<Value, BibleFailure>>, _ request: Int) -> Deferred<Value?> {
    set(state.loading())
    return response.recover { _ in .failure(.unavailable) }.map { [weak self] result in
      guard let self = self, self.isCurrent(request) else { return nil }
      switch result {
      case .success(let value): return value
      case .failure(let reason):
        self.set(self.state.failed(reason))
        return nil
      }
    }
  }

  private func begin() -> Int {
    lastRequest += 1
    return lastRequest
  }

  private func isCurrent(_ request: Int) -> Bool { request == lastRequest }

  private func bookWith(_ id: String) -> BibleBook? { state.books.first { $0.id == id } }
}
