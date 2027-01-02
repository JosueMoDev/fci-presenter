import Core
import Foundation

public final class VerseFinder {
  public var onChange: (() -> Void)?
  public private(set) var matches = BibleMatches()
  public private(set) var marked: Int?
  public private(set) var isSearching = false
  public private(set) var settled: Deferred<Void> = .value(())
  private let source: BibleProvider
  private var lastRequest = 0

  public init(source: BibleProvider) {
    self.source = source
  }

  public var markedMatch: VerseMatch? {
    guard let marked = marked, marked < matches.shown.count else { return nil }
    return matches.shown[marked]
  }

  public func find(_ version: BibleVersion, _ words: String, marksFirst: Bool) {
    isSearching = true
    marked = nil
    lastRequest += 1
    let request = lastRequest
    settled = source.search(version, words).map { [weak self] result -> Void in
      guard let self = self, request == self.lastRequest else { return }
      self.isSearching = false
      switch result {
      case .success(let found): self.matches = found
      case .failure: self.matches = BibleMatches()
      }
      self.marked = marksFirst && !self.matches.shown.isEmpty ? 0 : nil
      self.onChange?()
    }
    onChange?()
  }

  public func clear() {
    lastRequest += 1
    isSearching = false
    marked = nil
    matches = BibleMatches()
    onChange?()
  }

  public func mark(_ index: Int) {
    marked = index
    onChange?()
  }

  public func moveMark(_ step: Int) {
    let count = matches.shown.count
    guard count > 0, !isSearching else { return }
    guard let current = marked else { return mark(step > 0 ? 0 : count - 1) }
    mark(min(max(current + step, 0), count - 1))
  }
}
