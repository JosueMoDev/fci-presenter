public struct Sermon: Hashable {
  public static let origin = ContentOrigin(module: "service", id: "sermon")
  public static let pointsOrigin = ContentOrigin(module: "service", id: "points")
  private static let allPointsId = "all-points"

  public let topic: String
  public let preacher: String
  public let title: PreacherTitle?
  public let design: CardDesign
  public let pointsMode: PointsMode
  public let points: [SermonPoint]

  public init(
    topic: String = "", preacher: String = "", title: PreacherTitle? = nil, design: CardDesign = .classic,
    pointsMode: PointsMode = .adding, points: [SermonPoint] = []
  ) {
    self.topic = topic
    self.preacher = preacher
    self.title = title
    self.design = design
    self.pointsMode = pointsMode
    self.points = points
  }

  public func with(
    topic: String? = nil, preacher: String? = nil, title: PreacherTitle?? = nil, design: CardDesign? = nil,
    pointsMode: PointsMode? = nil, points: [SermonPoint]? = nil
  ) -> Sermon {
    Sermon(
      topic: topic ?? self.topic, preacher: preacher ?? self.preacher, title: title ?? self.title,
      design: design ?? self.design, pointsMode: pointsMode ?? self.pointsMode, points: points ?? self.points)
  }

  public var hasCard: Bool { !topic.isBlank || !preacher.isBlank }
  public var isEmpty: Bool { !hasCard && points.isEmpty }
  public var isComplete: Bool { !topic.isBlank && !preacher.isBlank }
  public var shownTitle: PreacherTitle? { title ?? (preacher.isBlank ? .brother : nil) }

  public var fullPreacher: String {
    preacher.isBlank ? "" : [title?.label, preacher.trimmed()].compactMap { $0 }.joined(separator: " ")
  }

  public func withPreacher(_ name: String) -> Sermon { with(preacher: name, title: .some(shownTitle)) }

  public func fragmentIdOf(_ pointId: String) -> String {
    pointsMode == .together ? Sermon.allPointsId : pointId
  }

  public func pointsContent() -> ProjectableContent {
    var fragments: [Fragment] = []
    if pointsMode != .together {
      fragments = points.enumerated().map { fragmentOf($0.offset, $0.element) }
    } else if !points.isEmpty {
      fragments = [
        Fragment(
          id: Sermon.allPointsId, text: points.map { $0.text.trimmed() }.joined(separator: "\n"), layout: .point,
          points: slide(0, points.count))
      ]
    }
    return ProjectableContent(origin: Sermon.pointsOrigin, title: "Puntos de la predicación", fragments: fragments)
  }

  public func pointsAfter(_ live: ProjectableContent, _ shown: Fragment) -> (
    content: ProjectableContent, fragmentId: String
  )? {
    let content = pointsContent()
    let fragments = content.fragments
    guard let first = fragments.first else { return nil }
    if fragments.contains(where: { $0.id == shown.id }) { return (content, shown.id) }
    if pointsMode == .together { return (content, Sermon.allPointsId) }
    if shown.id == Sermon.allPointsId { return (content, first.id) }
    let place = live.fragments.firstIndex { $0.id == shown.id } ?? -1
    var inserted = fragments
    inserted.insert(shown, at: min(max(place, 0), fragments.count))
    return (content.with(fragments: inserted), shown.id)
  }

  private func fragmentOf(_ index: Int, _ point: SermonPoint) -> Fragment {
    Fragment(
      id: point.id, text: point.text.trimmed(), citation: "Punto \(index + 1)", layout: .point,
      points: slide(pointsMode == .oneByOne ? index : 0, index + 1))
  }

  private func slide(_ start: Int, _ end: Int) -> PointsSlide {
    PointsSlide(
      mode: pointsMode,
      points: (start..<end).map { index in
        SlidePoint(
          number: index + 1, text: points[index].styled.trimmed, subpoints: points[index].subpoints,
          isPast: pointsMode == .adding && index < end - 1)
      },
      topic: topic.trimmed())
  }

  public func toProjectable() -> ProjectableContent {
    ProjectableContent(
      origin: Sermon.origin, title: "Tarjeta de la predicación",
      fragments: [
        Fragment(id: "card", text: topic.trimmed(), attribution: fullPreacher, layout: .lowerCard, design: design)
      ])
  }
}
