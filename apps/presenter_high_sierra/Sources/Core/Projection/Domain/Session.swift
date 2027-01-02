public struct Session: Hashable {
  public let projection: ProjectionState
  public let background: String
  public let backgroundGroup: BackgroundGroup?

  public init(projection: ProjectionState, background: String, backgroundGroup: BackgroundGroup? = nil) {
    self.projection = projection
    self.background = background
    self.backgroundGroup = backgroundGroup
  }

  public init(json: JSON) throws {
    guard let projection = json["projection"], projection.object != nil,
      let background = json["background"]?.string
    else { throw FormatError("Invalid session") }
    self.init(
      projection: try ProjectionState(json: projection),
      background: background,
      backgroundGroup: BackgroundGroup.tryFromJson(json["backgroundGroup"]))
  }

  public func toJson() -> JSON {
    var json: [String: JSON] = ["projection": projection.toJson(), "background": .string(background)]
    if let group = backgroundGroup { json["backgroundGroup"] = group.toJson() }
    return .object(json)
  }
}
