import Foundation

public protocol BibleFiles: AnyObject {
  func names() throws -> Set<String>

  func read(_ name: String) throws -> Data
}

public final class FolderBibleFiles: BibleFiles {
  private let folder: URL

  public init(_ folder: URL) {
    self.folder = folder
  }

  public func names() throws -> Set<String> {
    Set(try FileManager.default.contentsOfDirectory(atPath: folder.path))
  }

  public func read(_ name: String) throws -> Data {
    try Data(contentsOf: folder.appendingPathComponent(name))
  }
}
