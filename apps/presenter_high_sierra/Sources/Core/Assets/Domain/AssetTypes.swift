public struct AssetCopy: Hashable {
  public let from: String
  public let to: String
  public let newNames: [String: String]
  public let created: [String]
  public let createdFolders: [String]
  public let removableFolders: [String]
  public let hasSubfolders: Bool

  public init(
    from: String, to: String, newNames: [String: String], created: [String], createdFolders: [String],
    removableFolders: [String], hasSubfolders: Bool
  ) {
    self.from = from
    self.to = to
    self.newNames = newNames
    self.created = created
    self.createdFolders = createdFolders
    self.removableFolders = removableFolders
    self.hasSubfolders = hasSubfolders
  }
}

public struct AssetFolderStatus: Hashable {
  public let path: String
  public let imageCount: Int?
  public let fileCount: Int

  public init(path: String, imageCount: Int? = nil, fileCount: Int = 0) {
    self.path = path
    self.imageCount = imageCount
    self.fileCount = fileCount
  }

  public var isAvailable: Bool { imageCount != nil }
}

public struct StoredImage: Hashable {
  public let name: String
  public let path: String

  public init(name: String, path: String) {
    self.name = name
    self.path = path
  }
}
