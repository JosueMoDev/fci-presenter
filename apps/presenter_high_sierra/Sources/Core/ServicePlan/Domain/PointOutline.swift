public struct OutlinePlace: Hashable {
  public let id: String
  public let offset: Int

  public init(id: String, offset: Int) {
    self.id = id
    self.offset = offset
  }
}

public struct OutlineLine: Hashable {
  public let id: String
  public let text: StyledText
  public let isSubpoint: Bool

  public init(id: String, text: StyledText = .empty, isSubpoint: Bool = false) {
    self.id = id
    self.text = text
    self.isSubpoint = isSubpoint
  }

  public func with(id: String? = nil, text: StyledText? = nil, isSubpoint: Bool? = nil) -> OutlineLine {
    OutlineLine(id: id ?? self.id, text: text ?? self.text, isSubpoint: isSubpoint ?? self.isSubpoint)
  }
}

public struct PointOutline: Hashable {
  public let lines: [OutlineLine]

  public init(_ lines: [OutlineLine]) {
    self.lines = lines
  }

  public static func of(_ points: [SermonPoint]) -> PointOutline {
    if points.isEmpty { return PointOutline([OutlineLine(id: newId())]) }
    return PointOutline(
      points.flatMap { point in
        [OutlineLine(id: point.id, text: point.styled)]
          + point.subpoints.map { OutlineLine(id: newId(), text: $0, isSubpoint: true) }
      })
  }

  public var points: [SermonPoint] {
    var points: [SermonPoint] = []
    for line in lines {
      let text = line.text.trimmed
      if text.text.isEmpty { continue }
      if line.isSubpoint, let owner = points.popLast() {
        points.append(owner.with(subpoints: owner.subpoints + [text]))
      } else {
        points.append(SermonPoint(id: line.id, text: text.text, marks: text.marks))
      }
    }
    return points
  }

  public func indexOf(_ id: String) -> Int { lines.firstIndex { $0.id == id } ?? -1 }

  public func numberOf(_ index: Int) -> Int { lines.prefix(index + 1).filter { !$0.isSubpoint }.count }

  public func pointAt(_ id: String) -> Int? {
    let index = indexOf(id)
    if index < 0 { return nil }
    let written = PointOutline(Array(lines[0...index])).points.count
    let total = points.count
    if total == 0 { return nil }
    return min(max(written == 0 ? 1 : written, 1), total) - 1
  }

  public func withText(_ id: String, _ text: StyledText) -> PointOutline {
    changing(id) { $0.with(text: text) }
  }

  public func withLevel(_ id: String, isSubpoint: Bool) -> PointOutline {
    let canBeSubpoint = indexOf(id) > 0
    return changing(id) { $0.with(isSubpoint: isSubpoint && canBeSubpoint) }
  }

  private func changing(_ id: String, _ change: (OutlineLine) -> OutlineLine) -> PointOutline {
    PointOutline(lines.map { $0.id == id ? change($0) : $0 })
  }

  public func split(_ id: String, _ offset: Int) -> (PointOutline, OutlinePlace) {
    let index = indexOf(id)
    let line = lines[index]
    if line.isSubpoint && line.text.isBlank {
      return (withLevel(id, isSubpoint: false), OutlinePlace(id: id, offset: 0))
    }
    let added = OutlineLine(id: newId(), text: line.text.part(offset), isSubpoint: line.isSubpoint)
    let isAtEnd = offset == line.text.text.length
    let place = isAtEnd && !line.isSubpoint ? endOf(index) : index + 1
    return (
      withText(id, line.text.part(0, offset)).inserting(place, [added]), OutlinePlace(id: added.id, offset: 0)
    )
  }

  public func joinedWithPrevious(_ id: String) -> (PointOutline, OutlinePlace) {
    let index = indexOf(id)
    if index <= 0 { return (self, OutlinePlace(id: id, offset: 0)) }
    let previous = lines[index - 1]
    var others = lines
    others.remove(at: index)
    return (
      PointOutline(others).withText(previous.id, previous.text.joinedWith(lines[index].text)),
      OutlinePlace(id: previous.id, offset: previous.text.text.length)
    )
  }

  public func pasted(_ id: String, _ start: Int, _ end: Int, _ written: String) -> (PointOutline, OutlinePlace) {
    let texts = pastedLinesIn(written)
    let index = indexOf(id)
    let line = lines[index]
    let before = line.text.part(0, start)
    let after = line.text.part(end)
    if texts.isEmpty { return (self, OutlinePlace(id: id, offset: start)) }
    var added = texts.map { OutlineLine(id: newId(), text: StyledText($0.text), isSubpoint: $0.isSubpoint) }
    if before.isBlank {
      added[0] = added[0].with(id: id, isSubpoint: line.isSubpoint && index > 0)
    }
    let last = added[added.count - 1].with(text: added[added.count - 1].text.joinedWith(after))
    added[added.count - 1] = last
    var others = lines
    others.remove(at: index)
    let kept: [OutlineLine] = before.isBlank ? [] : [line.with(text: before)]
    return (
      PointOutline(Array(others.prefix(index)) + kept + added + Array(others.dropFirst(index))),
      OutlinePlace(id: last.id, offset: last.text.text.length)
    )
  }

  public func moved(_ id: String, _ step: Int) -> PointOutline {
    let index = indexOf(id)
    let end = endOf(index)
    let block = Array(lines[index..<end])
    let rest = Array(lines.prefix(index)) + Array(lines.dropFirst(end))
    if lines[index].isSubpoint {
      let target = index + step
      let isInside = target > 0 && target < lines.count && lines[target].isSubpoint
      return isInside ? PointOutline(rest).inserting(target, block) : self
    }
    let starts = rest.enumerated().filter { !$0.element.isSubpoint }.map { $0.offset } + [rest.count]
    let target = (starts.firstIndex(of: index) ?? -1) + step
    return target < 0 || target >= starts.count ? self : PointOutline(rest).inserting(starts[target], block)
  }

  private func endOf(_ index: Int) -> Int {
    if lines[index].isSubpoint { return index + 1 }
    return lines.indices.first { $0 > index && !lines[$0].isSubpoint } ?? lines.count
  }

  private func inserting(_ place: Int, _ added: [OutlineLine]) -> PointOutline {
    var all = lines
    all.insert(contentsOf: added, at: place)
    return PointOutline(all)
  }
}
