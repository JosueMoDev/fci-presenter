import Core
import Foundation

public final class BibleMatchesController {
  public let store = Store<BibleMatches?>(nil)
  private let bible: BibleController
  private let queries: LibraryQueries
  private var asked: (String, String)?
  private var subscriptions: [Subscription] = []

  public init(bible: BibleController, queries: LibraryQueries) {
    self.bible = bible
    self.queries = queries
    subscriptions = [
      queries.store(.bible).observeChanges { [weak self] _ in self?.refresh() },
      bible.store.observeChanges { [weak self] _ in self?.refresh() },
    ]
    refresh()
  }

  public var state: BibleMatches? { store.value }

  public var words: String? { bibleWordsOf(queries.query(.bible), bible.state.books) }

  public func current() -> Deferred<BibleMatches?> {
    guard let version = bible.state.version, let query = words else { return .value(nil) }
    return search(version, query)
  }

  private func refresh() {
    guard let version = bible.state.version, let query = words else {
      asked = nil
      if store.value != nil { store.set(nil) }
      return
    }
    let key = (version.id, query)
    if let before = asked, before == key { return }
    asked = key
    search(version, query).onValue { [weak self] matches in
      guard let self = self, let now = self.asked, now == key else { return }
      if self.store.value != matches { self.store.set(matches) }
    }
  }

  private func search(_ version: BibleVersion, _ query: String) -> Deferred<BibleMatches?> {
    bible.source.search(version, query).map { result in
      switch result {
      case .success(let matches): return matches
      case .failure: return BibleMatches()
      }
    }
  }
}
