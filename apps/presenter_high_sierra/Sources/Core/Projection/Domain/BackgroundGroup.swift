public struct BackgroundGroup: Hashable {
  public let images: [String]
  public let pace: BackgroundPace

  public init(images: [String], pace: BackgroundPace = .oneMinute) {
    self.images = images
    self.pace = pace
  }

  public static let minImages = 2

  public static func tryFromJson(_ json: JSON?, atLeast: Int = minImages) -> BackgroundGroup? {
    guard let names = json?["images"]?.array, let pace = json?["pace"] else { return nil }
    let images = names.compactMap { $0.string }
    if images.count < atLeast { return nil }
    return BackgroundGroup(
      images: images, pace: pace.string.flatMap(BackgroundPace.init(rawValue:)) ?? .oneMinute)
  }

  public func renamed(_ newNames: [String: String]) -> BackgroundGroup {
    BackgroundGroup(images: images.map { newNames[$0] ?? $0 }, pace: pace)
  }

  public func with(images: [String]? = nil, pace: BackgroundPace? = nil) -> BackgroundGroup {
    BackgroundGroup(images: images ?? self.images, pace: pace ?? self.pace)
  }

  public func toJson() -> JSON {
    ["images": JSON(strings: images), "pace": .string(pace.rawValue)]
  }
}
