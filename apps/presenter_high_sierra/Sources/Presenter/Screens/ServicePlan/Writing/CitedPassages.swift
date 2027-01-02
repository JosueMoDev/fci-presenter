import Core
import Foundation

public func citationsInPoints(_ points: [SermonPoint], _ books: [BibleBook]) -> [WrittenCitation] {
  var seen: Set<WrittenCitation> = []
  return points.flatMap { point in ([point.styled] + point.subpoints).flatMap { citationsIn($0.text, books) } }
    .filter { seen.insert($0).inserted }
}

public func isAlreadyIn(_ plan: ServicePlan, _ citation: WrittenCitation) -> Bool {
  plan.itemsIn(.verses).contains { item in
    guard let passage = passageOf(item.content.origin) else { return false }
    return passage.bookId == citation.book.id && passage.chapter == citation.chapter
      && (citation.firstVerse...max(citation.firstVerse, citation.lastVerse)).allSatisfy(passage.covers)
  }
}

public func labelOf(_ citation: WrittenCitation) -> String {
  let verses = citation.firstVerse == citation.lastVerse ? "\(citation.firstVerse)" : "\(citation.firstVerse)-\(citation.lastVerse)"
  return "\(citation.book.name) \(citation.chapter):\(verses)"
}

public final class CitedPassages {
  public var onChange: (() -> Void)?
  public private(set) var books: [BibleBook] = []
  private var version: BibleVersion?
  private var passages: [WrittenCitation: ProjectableContent?] = [:]
  private var loading: Set<WrittenCitation> = []
  private let source: BibleProvider

  public init(source: BibleProvider, wantedVersion: String) {
    self.source = source
    source.versions().then { [weak self] found -> Deferred<Void> in
      let versions = (try? found.get()) ?? []
      guard let self = self, let version = versions.first(where: { $0.id == wantedVersion }) ?? versions.first else {
        return .value(())
      }
      return source.books(version).map { [weak self] books in
        guard let self = self, let books = try? books.get() else { return }
        self.version = version
        self.books = books
        self.onChange?()
      }
    }.onValue { _ in }
  }

  public func passage(_ citation: WrittenCitation) -> ProjectableContent? {
    if let known = passages[citation] { return known }
    load(citation)
    return nil
  }

  private func load(_ citation: WrittenCitation) {
    guard let version = version, !loading.contains(citation) else { return }
    loading.insert(citation)
    source.chapter(version, citation.book, citation.chapter).onValue { [weak self] chapter in
      guard let self = self else { return }
      self.loading.remove(citation)
      self.passages[citation] = .some((try? chapter.get())?.passageReference(citation.firstVerse, citation.lastVerse))
      self.onChange?()
    }
  }
}
