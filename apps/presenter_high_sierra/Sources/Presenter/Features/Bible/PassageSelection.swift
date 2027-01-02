import Core

public struct PassageSelection: Equatable {
  public let chapter: BibleChapter
  private let mark: Int
  private let chosen: Set<Int>
  private let start: Int?

  public init(_ chapter: BibleChapter) {
    self.init(chapter, 0, [], nil)
  }

  private init(_ chapter: BibleChapter, _ mark: Int, _ chosen: Set<Int>, _ start: Int? = nil) {
    self.chapter = chapter
    self.mark = mark
    self.chosen = chosen
    self.start = start
  }

  public var markedVerse: Int { verseAt(mark) }

  public var reference: ProjectableContent? {
    chapter.referenceTo(chapter.verses.filter(covers).flatMap(numbersOf))
  }

  public var label: String? {
    guard let passage = VerseId.tryParse(reference?.origin.id ?? "") else { return nil }
    return "\(chapter.title):\(passage.label)"
  }

  public func covers(_ part: VerseText) -> Bool { chosen.contains(part.verse) }

  public func choosing(_ number: Int) -> PassageSelection {
    guard let index = indexOf(number) else { return self }
    guard let start = start, start != index else { return PassageSelection(chapter, index, [verseAt(index)], index) }
    return ranging(start, index, [])
  }

  public func spanning(_ from: Int, _ to: Int, isAdding: Bool = false) -> PassageSelection {
    guard let first = indexOf(from), let end = indexOf(to) else { return self }
    return ranging(first, end, isAdding ? chosen : [])
  }

  public func toggling(_ number: Int) -> PassageSelection {
    guard let index = indexOf(number) else { return self }
    let verse = verseAt(index)
    var next = chosen.filter { $0 != verse }
    if !chosen.contains(verse) { next.insert(verse) }
    return PassageSelection(chapter, index, next)
  }

  public func movedTo(_ other: BibleChapter) -> PassageSelection {
    let numbers = Set(chapter.verses.filter(covers).flatMap(numbersOf))
    let moved = PassageSelection(other)
    let newStart = start.flatMap { moved.indexOf(verseAt($0)) }
    let kept = Set(other.verses.filter { part in numbers.contains(where: part.covers) }.map { $0.verse })
    return PassageSelection(other, moved.indexOf(markedVerse) ?? 0, kept, newStart)
  }

  public func includes(_ number: Int) -> Bool { chapter.verses.contains { $0.covers(number) && covers($0) } }

  public func movingMark(_ step: Int) -> PassageSelection {
    let next = mark + step
    guard next >= 0, next < chapter.verses.count else { return self }
    return PassageSelection(chapter, next, chosen, start)
  }

  private func ranging(_ from: Int, _ to: Int, _ kept: Set<Int>) -> PassageSelection {
    PassageSelection(chapter, to, kept.union((min(from, to)...max(from, to)).map(verseAt)))
  }

  private func verseAt(_ index: Int) -> Int { chapter.verses[index].verse }

  private func indexOf(_ number: Int) -> Int? { chapter.verses.firstIndex { $0.covers(number) } }

  private func numbersOf(_ part: VerseText) -> [Int] { Array(part.verse...part.lastVerse) }
}
