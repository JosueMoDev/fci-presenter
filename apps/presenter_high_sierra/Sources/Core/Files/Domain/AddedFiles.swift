public struct RejectedFile: Hashable {
  public let name: String
  public let reason: FileFailure

  public init(name: String, reason: FileFailure) {
    self.name = name
    self.reason = reason
  }
}

public struct UnplayableVideo: Hashable {
  public let name: String
  public let file: String
  public let canConvert: Bool

  public init(name: String, file: String, canConvert: Bool) {
    self.name = name
    self.file = file
    self.canConvert = canConvert
  }
}

public struct AddedFiles: Hashable {
  public let contents: [ProjectableContent]
  public let rejected: [RejectedFile]
  public let unplayable: [UnplayableVideo]

  public init(contents: [ProjectableContent] = [], rejected: [RejectedFile] = [], unplayable: [UnplayableVideo] = []) {
    self.contents = contents
    self.rejected = rejected
    self.unplayable = unplayable
  }
}
