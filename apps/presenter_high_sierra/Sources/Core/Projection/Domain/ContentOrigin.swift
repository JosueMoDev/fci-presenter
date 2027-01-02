public struct ContentOrigin: Hashable {
  public let module: String
  public let id: String

  public init(module: String, id: String) {
    self.module = module
    self.id = id
  }

  public func with(id: String) -> ContentOrigin {
    ContentOrigin(module: module, id: id)
  }
}
