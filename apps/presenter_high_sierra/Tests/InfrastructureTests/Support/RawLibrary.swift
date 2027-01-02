import Foundation
import SQLite3
import XCTest

struct RawSQLFailure: Error {
  let message: String
}

enum RawLibrary {
  static func run(_ path: String, _ sql: String, version: Int? = nil) throws {
    var handle: OpaquePointer?
    guard sqlite3_open(path, &handle) == SQLITE_OK, let database = handle else { throw RawSQLFailure(message: "open \(path)") }
    defer { sqlite3_close(database) }
    var script = sql
    if let version = version { script += ";\nPRAGMA user_version = \(version)" }
    var error: UnsafeMutablePointer<CChar>?
    guard sqlite3_exec(database, script, nil, nil, &error) == SQLITE_OK else {
      let message = error.map { String(cString: $0) } ?? "exec"
      sqlite3_free(error)
      throw RawSQLFailure(message: message)
    }
  }
}

final class LibraryFile {
  let folder: URL
  let path: String

  init(_ prefix: String) {
    folder = temporaryFolder(prefix)
    path = folder.appendingPathComponent("library.sqlite").path
  }

  func remove() { try? FileManager.default.removeItem(at: folder) }
}
