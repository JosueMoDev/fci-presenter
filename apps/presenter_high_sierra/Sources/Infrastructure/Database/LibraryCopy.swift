import Foundation

public enum LibraryCopyResult: Equatable {
  case alreadyOwn
  case nothingToCopy
  case copied
  case failed
}

public enum LibraryCopy {
  public static func copyIfNeeded(from source: String, to target: String) -> LibraryCopyResult {
    let files = FileManager.default
    if files.fileExists(atPath: target) { return .alreadyOwn }
    if !files.fileExists(atPath: source) { return .nothingToCopy }
    let temporary = target + ".copying"
    do {
      try files.createDirectory(
        atPath: (target as NSString).deletingLastPathComponent, withIntermediateDirectories: true)
      try? files.removeItem(atPath: temporary)
      let original = try SQLiteConnection(path: source, readOnly: true)
      let copy = try SQLiteConnection(path: temporary)
      try original.backup(into: copy)
      try LibraryMigration.prepare(copy)
      try files.moveItem(atPath: temporary, toPath: target)
      return .copied
    } catch {
      try? files.removeItem(atPath: temporary)
      return .failed
    }
  }
}
