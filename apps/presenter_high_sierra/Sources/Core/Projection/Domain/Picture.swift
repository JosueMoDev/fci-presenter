public struct Picture: Hashable {
  public let file: String
  public let page: Int?

  public init(file: String, page: Int? = nil) {
    self.file = file
    self.page = page
  }
}
