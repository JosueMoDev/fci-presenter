public func projectionStateToJson(_ state: ProjectionState) -> JSON {
  [
    "mode": .string(state.mode.rawValue),
    "liveFragmentId": JSON(state.liveFragment?.id),
    "liveContent": state.liveContent.map(contentToJson) ?? .null,
  ]
}

public func projectionStateFromJson(_ json: JSON) throws -> ProjectionState {
  let mode = try modeFromJson(json["mode"])
  guard let contentJson = json["liveContent"], !contentJson.isNull else {
    return ProjectionState(mode: mode)
  }
  let content = try contentFromJson(contentJson)
  guard let fragment = content.fragments.first(where: { .string($0.id) == json["liveFragmentId"] })
  else { throw FormatError("Unknown live fragment") }
  return ProjectionState(liveContent: content, liveFragment: fragment, mode: mode)
}

private func modeFromJson(_ name: JSON?) throws -> ProjectionMode {
  guard let mode = name?.string.flatMap(ProjectionMode.init(rawValue:)) else {
    throw FormatError("Unknown projection mode")
  }
  return mode
}

private func contentToJson(_ content: ProjectableContent) -> JSON {
  var json: [String: JSON] = [
    "module": .string(content.origin.module),
    "id": .string(content.origin.id),
    "title": .string(content.title),
    "fragments": .array(content.fragments.map(fragmentToJson)),
  ]
  if let interval = content.interval { json["interval"] = .int(interval.seconds) }
  return .object(json)
}

private func contentFromJson(_ json: JSON) throws -> ProjectableContent {
  guard let module = json["module"]?.string, let id = json["id"]?.string,
    let title = json["title"]?.string, let fragments = json["fragments"]?.array
  else { throw FormatError("Invalid projectable content") }
  return ProjectableContent(
    origin: ContentOrigin(module: module, id: id),
    title: title,
    fragments: try fragments.map(fragmentFromJson),
    interval: SlideInterval.tryFromSeconds(json["interval"]))
}
