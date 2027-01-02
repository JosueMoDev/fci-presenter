import Foundation

func nameOf(_ path: String) -> String { path.components(separatedBy: "/").last ?? path }

func hasSameContent(_ one: String, _ other: String) -> Bool {
  let files = FileManager.default
  guard let first = try? files.attributesOfItem(atPath: one)[.size] as? NSNumber,
    let second = try? files.attributesOfItem(atPath: other)[.size] as? NSNumber, first == second,
    let reading = FileHandle(forReadingAtPath: one), let comparing = FileHandle(forReadingAtPath: other)
  else { return false }
  defer {
    reading.closeFile()
    comparing.closeFile()
  }
  let chunk = 1 << 18
  while true {
    let left = reading.readData(ofLength: chunk)
    let right = comparing.readData(ofLength: chunk)
    if left != right { return false }
    if left.isEmpty { return true }
  }
}

func createExclusively(_ path: String) -> Bool {
  let descriptor = open(path, O_WRONLY | O_CREAT | O_EXCL, 0o644)
  guard descriptor >= 0 else { return false }
  close(descriptor)
  return true
}

struct FolderNotEmpty: Error {}

func removeEmptyFolder(_ path: String) throws {
  guard rmdir(path) == 0 else { throw FolderNotEmpty() }
}

func removeEntry(_ path: String) throws {
  var isFolder: ObjCBool = false
  guard FileManager.default.fileExists(atPath: path, isDirectory: &isFolder) else { return }
  if isFolder.boolValue { try removeEmptyFolder(path) } else { try FileManager.default.removeItem(atPath: path) }
}

struct CopiedFile {
  let name: String
  let isNew: Bool
}

struct FileCopyError: Error {}

func copyWithoutReplacing(_ source: String, _ folder: String, onCreated: ((String) -> Void)? = nil) throws -> CopiedFile {
  let files = FileManager.default
  let name = nameOf(source)
  let dot = (name as NSString).range(of: ".", options: .backwards).location
  let hasExtension = dot != NSNotFound && dot > 0
  let base = hasExtension ? (name as NSString).substring(to: dot) : name
  let fileExtension = hasExtension ? (name as NSString).substring(from: dot) : ""
  var number = 1
  while true {
    let candidate = number == 1 ? name : "\(base) (\(number))\(fileExtension)"
    let target = "\(folder)/\(candidate)"
    number += 1
    var isFolder: ObjCBool = false
    if files.fileExists(atPath: target, isDirectory: &isFolder) {
      if !isFolder.boolValue && hasSameContent(source, target) { return CopiedFile(name: candidate, isNew: false) }
      continue
    }
    guard createExclusively(target) else { throw FileCopyError() }
    onCreated?(target)
    try files.removeItem(atPath: target)
    try files.copyItem(atPath: source, toPath: target)
    if !hasSameContent(source, target) { throw FileCopyError() }
    return CopiedFile(name: candidate, isNew: true)
  }
}
