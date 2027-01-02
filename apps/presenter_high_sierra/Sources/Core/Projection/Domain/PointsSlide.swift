public struct SlidePoint: Hashable {
  public let number: Int
  public let text: StyledText
  public let subpoints: [StyledText]
  public let isPast: Bool

  public init(number: Int, text: StyledText, subpoints: [StyledText] = [], isPast: Bool = false) {
    self.number = number
    self.text = text
    self.subpoints = subpoints
    self.isPast = isPast
  }
}

public struct PointsSlide: Hashable {
  public let mode: PointsMode
  public let points: [SlidePoint]
  public let topic: String

  public init(mode: PointsMode, points: [SlidePoint], topic: String = "") {
    self.mode = mode
    self.points = points
    self.topic = topic
  }

  public static func tryFromJson(_ json: JSON?) -> PointsSlide? {
    guard let mode = json?["mode"]?.string, let topic = json?["topic"]?.string,
      let points = json?["points"]?.array
    else { return nil }
    return PointsSlide(
      mode: PointsMode(rawValue: mode) ?? .adding,
      points: points.compactMap { point in
        guard let number = point["number"]?.int, let subpoints = point["subpoints"]?.array else {
          return nil
        }
        return SlidePoint(
          number: number,
          text: StyledText.fromJson(point["text"]),
          subpoints: subpoints.map { StyledText.fromJson($0) },
          isPast: point["isPast"] == .bool(true))
      },
      topic: topic)
  }

  public func toJson() -> JSON {
    [
      "mode": .string(mode.rawValue),
      "topic": .string(topic),
      "points": .array(
        points.map { point in
          [
            "number": .int(point.number),
            "text": point.text.toJson(),
            "subpoints": .array(point.subpoints.map { $0.toJson() }),
            "isPast": .bool(point.isPast),
          ]
        }),
    ]
  }
}
