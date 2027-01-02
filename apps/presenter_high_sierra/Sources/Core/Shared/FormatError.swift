public struct FormatError: Error, Equatable {
  public let message: String

  public init(_ message: String) {
    self.message = message
  }
}
