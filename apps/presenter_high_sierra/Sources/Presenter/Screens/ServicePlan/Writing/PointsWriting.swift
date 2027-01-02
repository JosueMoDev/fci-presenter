import AppKit
import Core

public final class PointsWriting {
  public var onChange: (() -> Void)?
  public var onLeave: (() -> Void)?
  private var lineViews: [String: WrittenLineView] = [:]
  private var base: Sermon
  private var outline: PointOutline
  private var activeId = ""
  private var browsed: Int?

  public init(sermon: Sermon, at: String?) {
    base = sermon
    outline = PointOutline.of(sermon.points)
    keepLines()
    if let start = outline.lines.first(where: { $0.id == at }) ?? outline.lines.first {
      goTo(OutlinePlace(id: start.id, offset: start.text.text.length))
    }
  }

  public var lines: [OutlineLine] { outline.lines }

  public var sermon: Sermon { base.with(points: outline.points) }

  public var formats: Set<TextFormat> { lineViews[activeId]?.formats ?? [] }

  public var canBeSubpoint: Bool { outline.indexOf(activeId) > 0 }

  public var isSubpoint: Bool { canBeSubpoint && lines[outline.indexOf(activeId)].isSubpoint }

  public var shownPoint: Int {
    let points = outline.points
    guard !points.isEmpty else { return 0 }
    return min(max(browsed ?? outline.pointAt(activeId) ?? 0, 0), points.count - 1)
  }

  public func lineOf(_ line: OutlineLine) -> WrittenLineView {
    if let view = lineViews[line.id] { return view }
    let view = WrittenLineView(id: line.id, styled: line.text, writing: self)
    lineViews[line.id] = view
    return view
  }

  public func indexOf(_ id: String) -> Int { outline.indexOf(id) }

  public func numberOf(_ index: Int) -> Int { outline.numberOf(index) }

  public func browse(_ step: Int) {
    browsed = shownPoint + step
    changed()
  }

  public func project(_ mode: PointsMode) {
    base = base.with(pointsMode: mode)
    changed()
  }

  public func toggle(_ format: TextFormat) {
    lineViews[activeId]?.toggle(format)
    focusActive()
  }

  public func toggleSubpoint() { level(isSubpoint: !isSubpoint) }

  public func level(isSubpoint: Bool) {
    outline = outline.withLevel(activeId, isSubpoint: isSubpoint)
    focusActive()
    changed()
  }

  public func move(_ step: Int) {
    outline = outline.moved(activeId, step)
    focusActive()
    changed()
  }

  public func breakLine() {
    guard let view = lineViews[activeId] else { return }
    let selection = view.selectedRange()
    let start = selection.location
    let end = selection.location + selection.length
    let styled = view.styled
    outline = outline.withText(activeId, styled.part(0, start).joinedWith(styled.part(end)))
    use(outline.split(activeId, start))
  }

  public func paste(_ id: String, _ replaced: NSRange, _ written: String) {
    use(outline.pasted(id, replaced.location, replaced.location + replaced.length, written))
  }

  public func joinWithPrevious() { use(outline.joinedWithPrevious(activeId)) }

  public func joinWithNext() {
    let next = outline.indexOf(activeId) + 1
    if next < lines.count { use(outline.joinedWithPrevious(lines[next].id)) }
  }

  @discardableResult
  public func goToLine(_ step: Int, atStart: Bool) -> Bool {
    let index = outline.indexOf(activeId) + step
    guard index >= 0, index < lines.count else { return false }
    let line = lines[index]
    goTo(OutlinePlace(id: line.id, offset: atStart ? 0 : line.text.text.length))
    return true
  }

  public func focusActive() {
    guard let view = lineViews[activeId] else { return }
    _ = view.window?.makeFirstResponder(view)
  }

  public func leave() { onLeave?() }

  func follow(_ id: String) {
    guard let view = lineViews[id], view.window?.firstResponder === view else { return }
    activeId = id
    browsed = nil
    outline = outline.withText(id, view.styled)
    changed()
  }

  private func use(_ change: (PointOutline, OutlinePlace)) {
    outline = change.0
    keepLines()
    goTo(change.1)
  }

  private func goTo(_ place: OutlinePlace) {
    activeId = place.id
    browsed = nil
    changed()
    lineViews[place.id]?.setSelectedRange(NSRange(location: place.offset, length: 0))
    focusActive()
  }

  private func keepLines() {
    let ids = Set(lines.map { $0.id })
    for id in lineViews.keys where !ids.contains(id) { lineViews[id] = nil }
    for line in lines {
      let view = lineOf(line)
      if view.styled != line.text { view.show(line.text) }
    }
  }

  private func changed() { onChange?() }
}
