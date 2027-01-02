public enum TextFamily: String, CaseIterable { case sans, serif }
public enum TextThickness: String, CaseIterable { case regular, bold }
public enum TextScale: String, CaseIterable { case large, medium, small }
public enum TextTone: String, CaseIterable { case white, cream, lilac }
public enum TextPlacement: String, CaseIterable { case center, justified }

public struct ProjectionTheme: Hashable {
  public let family: TextFamily
  public let thickness: TextThickness
  public let scale: TextScale
  public let tone: TextTone
  public let placement: TextPlacement
  public let hasShadow: Bool

  public init(
    family: TextFamily = .sans, thickness: TextThickness = .regular, scale: TextScale = .large,
    tone: TextTone = .white, placement: TextPlacement = .center, hasShadow: Bool = false
  ) {
    self.family = family
    self.thickness = thickness
    self.scale = scale
    self.tone = tone
    self.placement = placement
    self.hasShadow = hasShadow
  }

  public init(json: JSON) {
    self.init(
      family: json["family"]?.string.flatMap(TextFamily.init(rawValue:)) ?? .sans,
      thickness: json["thickness"]?.string.flatMap(TextThickness.init(rawValue:)) ?? .regular,
      scale: json["scale"]?.string.flatMap(TextScale.init(rawValue:)) ?? .large,
      tone: json["tone"]?.string.flatMap(TextTone.init(rawValue:)) ?? .white,
      placement: json["placement"]?.string.flatMap(TextPlacement.init(rawValue:)) ?? .center,
      hasShadow: json["hasShadow"] == .bool(true))
  }

  public func with(
    family: TextFamily? = nil, thickness: TextThickness? = nil, scale: TextScale? = nil, tone: TextTone? = nil,
    placement: TextPlacement? = nil, hasShadow: Bool? = nil
  ) -> ProjectionTheme {
    ProjectionTheme(
      family: family ?? self.family, thickness: thickness ?? self.thickness, scale: scale ?? self.scale,
      tone: tone ?? self.tone, placement: placement ?? self.placement, hasShadow: hasShadow ?? self.hasShadow)
  }

  public func toJson() -> JSON {
    [
      "family": .string(family.rawValue), "thickness": .string(thickness.rawValue), "scale": .string(scale.rawValue),
      "tone": .string(tone.rawValue), "placement": .string(placement.rawValue), "hasShadow": .bool(hasShadow),
    ]
  }
}
