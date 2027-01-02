public func fragmentToJson(_ fragment: Fragment) -> JSON {
  var json: [String: JSON] = [
    "id": .string(fragment.id),
    "text": .string(fragment.text),
    "citation": JSON(fragment.citation),
    "attribution": JSON(fragment.attribution),
    "layout": .string(fragment.layout.rawValue),
  ]
  if let picture = fragment.picture {
    json["picture"] = ["file": .string(picture.file), "page": JSON(picture.page)]
  }
  if let video = fragment.video { json["video"] = .string(video) }
  if !fragment.names.isEmpty { json["names"] = JSON(strings: fragment.names) }
  if fragment.design != .classic { json["design"] = .string(fragment.design.rawValue) }
  if let points = fragment.points { json["points"] = points.toJson() }
  return .object(json)
}

public func fragmentFromJson(_ json: JSON) throws -> Fragment {
  guard let id = json["id"]?.string, let text = json["text"]?.string,
    let citation = json["citation"], citation.isNull || citation.string != nil,
    let attribution = json["attribution"], attribution.isNull || attribution.string != nil
  else { throw FormatError("Invalid fragment") }
  return Fragment(
    id: id,
    text: text,
    citation: citation.string,
    attribution: attribution.string,
    layout: json["layout"]?.string.flatMap(FragmentLayout.init(rawValue:)) ?? .full,
    picture: pictureFromJson(json["picture"]),
    video: json["video"]?.string,
    names: json["names"]?.strings ?? [],
    design: json["design"]?.string.flatMap(CardDesign.init(rawValue:)) ?? .classic,
    points: PointsSlide.tryFromJson(json["points"]))
}

private func pictureFromJson(_ json: JSON?) -> Picture? {
  guard let file = json?["file"]?.string, let page = json?["page"], page.isNull || page.int != nil
  else { return nil }
  return Picture(file: file, page: page.int)
}
