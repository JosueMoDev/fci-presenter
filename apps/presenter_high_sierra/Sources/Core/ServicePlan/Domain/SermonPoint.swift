public struct SermonPoint: Hashable {
  public let id: String
  public let text: String
  public let marks: [TextMark]
  public let subpoints: [StyledText]

  public init(id: String, text: String, marks: [TextMark] = [], subpoints: [StyledText] = []) {
    self.id = id
    self.text = text
    self.marks = marks
    self.subpoints = subpoints
  }

  public static func listFromJson(_ json: JSON?) -> [SermonPoint] {
    guard let points = json?.array else { return [] }
    return points.compactMap { point in
      guard let id = point["id"]?.string, let text = point["text"]?.string else { return nil }
      var subpoints: [StyledText] = []
      if let detail = point["detail"]?.string, !detail.isBlank { subpoints.append(StyledText(detail.trimmed())) }
      if let written = point["subpoints"]?.array { subpoints += written.map { StyledText.fromJson($0) } }
      return SermonPoint(
        id: id, text: text, marks: StyledText.marksFromJson(point["marks"], length: text.length),
        subpoints: subpoints)
    }
  }

  public var styled: StyledText { StyledText(text, marks: marks) }

  public func with(subpoints: [StyledText]) -> SermonPoint {
    SermonPoint(id: id, text: text, marks: marks, subpoints: subpoints)
  }

  public func toJson() -> JSON {
    var json = styled.toJson().object ?? [:]
    json["id"] = .string(id)
    if !subpoints.isEmpty { json["subpoints"] = .array(subpoints.map { $0.toJson() }) }
    return .object(json)
  }
}
