public enum SongBackground: Hashable {
  case motion(MotionBackground, behind: BackgroundGroup?)
  case images(BackgroundGroup)

  public static func tryFromJson(_ json: JSON?) -> SongBackground? {
    if let motion = json?["motion"] {
      return MotionBackground.tryFromJson(motion).map { .motion($0, behind: groupIn(json)) }
    }
    return groupIn(json).map { .images($0) }
  }

  private static func groupIn(_ json: JSON?) -> BackgroundGroup? {
    guard let images = json?["images"] else { return nil }
    return BackgroundGroup.tryFromJson(images, atLeast: 1)
  }

  public var group: BackgroundGroup? {
    switch self {
    case .motion(_, let behind): return behind
    case .images(let group): return group
    }
  }

  public var imageNames: [String] { group?.images ?? [] }

  public func renamed(_ newNames: [String: String]) -> SongBackground {
    switch self {
    case .motion(let motion, let behind): return .motion(motion, behind: behind?.renamed(newNames))
    case .images(let group): return .images(group.renamed(newNames))
    }
  }

  public func toJson() -> JSON {
    var json: [String: JSON] = [:]
    if case .motion(let motion, _) = self { json["motion"] = motion.toJson() }
    if let group = group { json["images"] = group.toJson() }
    return .object(json)
  }
}
