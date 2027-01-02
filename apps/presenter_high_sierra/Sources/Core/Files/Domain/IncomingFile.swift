import Foundation

public struct IncomingFile {
  public let name: String
  public let source: URL

  public init(name: String, source: URL) {
    self.name = name
    self.source = source
  }

  public init(_ source: URL) {
    self.init(name: source.lastPathComponent, source: source)
  }

  public func read() throws -> Data { try Data(contentsOf: source) }

  public func head(_ count: Int = 64) throws -> Data {
    let handle = try FileHandle(forReadingFrom: source)
    defer { handle.closeFile() }
    return handle.readData(ofLength: count)
  }
}
