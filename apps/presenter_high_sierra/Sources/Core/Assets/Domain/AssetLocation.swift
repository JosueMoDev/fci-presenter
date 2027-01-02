public struct AssetLocation: Hashable {
  public let path: String
  public let permission: String?

  public init(path: String, permission: String? = nil) {
    self.path = path
    self.permission = permission
  }

  public static func tryFromJson(_ json: JSON?) -> AssetLocation? {
    guard let path = json?["path"]?.string, let permission = json?["permission"],
      permission.isNull || permission.string != nil
    else { return nil }
    return AssetLocation(path: path, permission: permission.string)
  }

  public func with(path: String) -> AssetLocation { AssetLocation(path: path, permission: permission) }

  public var folder: String {
    let parts = path.components(separatedBy: "/").filter { !$0.isEmpty }
    let isFolder = parts.count > 1 && parts[parts.count - 1] == "assets" && parts[parts.count - 2] == "fci"
    if isFolder { return path }
    let base = path.hasSuffix("/") ? path : "\(path)/"
    return parts.last == "fci" ? "\(base)assets" : "\(base)fci/assets"
  }

  public func toJson() -> JSON { ["path": .string(path), "permission": JSON(permission)] }
}
