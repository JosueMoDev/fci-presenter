import Core
import Foundation

public final class LocalAssetStore: AssetStore {
  private static let extensions = [".jpg", ".jpeg", ".png"]
  private static let finderFile = ".DS_Store"

  private let access: LocationAccess
  private let queue = DispatchQueue(label: "org.fraternidadcristiana.presenter.assets", qos: .userInitiated)
  private var folder: String?

  public init(_ access: LocationAccess) {
    self.access = access
  }

  public func inspect(_ location: AssetLocation?) -> Deferred<AssetFolderStatus> {
    access.open(location).then { [queue] opened -> Deferred<AssetFolderStatus> in
      guard let opened = opened else { return .value(LocalAssetStore.unavailable(location)) }
      return Deferred.on(queue) { LocalAssetStore.status(of: opened) }
    }.recover { _ in LocalAssetStore.unavailable(location) }
  }

  public func open(_ location: AssetLocation?) -> Deferred<AssetFolderStatus> {
    folder = nil
    return access.open(location).then { [weak self, queue] opened -> Deferred<AssetFolderStatus> in
      guard let opened = opened else { return .value(LocalAssetStore.unavailable(location)) }
      return Deferred.on(queue) { () -> String in
        try LocalAssetStore.createFolders(opened)
        return opened.folder
      }.then { folder -> Deferred<AssetFolderStatus> in
        self?.folder = folder
        return self?.inspect(location) ?? .value(LocalAssetStore.unavailable(location))
      }
    }.recover { _ in LocalAssetStore.unavailable(location) }
  }

  public func copy(from: AssetLocation?, to: AssetLocation?, onProgress: @escaping (Double) -> Void)
    -> Deferred<AssetCopy?>
  {
    access.open(from).then { [access] source in access.open(to).map { (source, $0) } }
      .then { [queue] pair -> Deferred<AssetCopy?> in
        guard let source = pair.0, let target = pair.1 else { return .value(nil) }
        return Deferred.on(queue) { LocalAssetStore.copyFiles(source, target, onProgress) }
      }.recover { _ in nil }
  }

  public func undo(_ copy: AssetCopy) -> Deferred<Void> {
    Deferred.on(queue) { LocalAssetStore.discard(copy.created, copy.createdFolders) }
  }

  public func removeOriginals(_ copy: AssetCopy) -> Deferred<Bool> {
    Deferred.on(queue) {
      if copy.hasSubfolders { return false }
      let originals = copy.newNames.map { ("\(copy.from)/\($0.key)", "\(copy.to)/\($0.value)") }
      for (original, copied) in originals where !hasSameContent(original, copied) { return false }
      let files = FileManager.default
      do {
        for (original, _) in originals { try files.removeItem(atPath: original) }
        for path in copy.removableFolders {
          let finderFile = "\(path)/\(LocalAssetStore.finderFile)"
          if files.fileExists(atPath: finderFile) { try files.removeItem(atPath: finderFile) }
          try removeEmptyFolder(path)
        }
        return true
      } catch {
        return false
      }
    }
  }

  public func images() -> Deferred<[StoredImage]?> {
    guard let folder = folder else { return .value(nil) }
    return Deferred.on(queue) { LocalAssetStore.imagesIn(folder) }
  }

  public func read(_ name: String) -> Deferred<Data?> {
    guard let path = fileNamed(name) else { return .value(nil) }
    return Deferred.on(queue) { try? Data(contentsOf: URL(fileURLWithPath: path)) }
  }

  public func locate(_ name: String) -> Deferred<URL?> {
    guard let path = fileNamed(name), FileManager.default.fileExists(atPath: path) else { return .value(nil) }
    return .value(URL(fileURLWithPath: path))
  }

  public func add(_ path: String) -> Deferred<String?> {
    guard let folder = folder, LocalAssetStore.isImage(nameOf(path)) else { return .value(nil) }
    return Deferred.on(queue) {
      var incomplete: String?
      do {
        return try copyWithoutReplacing(path, folder) { incomplete = $0 }.name
      } catch {
        if let created = incomplete { LocalAssetStore.discard([created], []) }
        return nil
      }
    }
  }

  public func save(_ name: String, _ bytes: Data) -> Deferred<Bool> {
    write(name) { target in try bytes.write(to: URL(fileURLWithPath: target)) }
  }

  public func saveFile(_ name: String, from source: URL) -> Deferred<Bool> {
    write(name) { target in
      try FileManager.default.removeItem(atPath: target)
      try FileManager.default.copyItem(at: source, to: URL(fileURLWithPath: target))
    }
  }

  public func delete(_ name: String) -> Deferred<Bool> {
    guard let path = fileNamed(name) else { return .value(false) }
    return Deferred.on(queue) { (try? FileManager.default.removeItem(atPath: path)) != nil }
  }

  private func write(_ name: String, _ fill: @escaping (String) throws -> Void) -> Deferred<Bool> {
    guard isServiceFileName(name), let path = fileNamed(name) else { return .value(false) }
    return Deferred.on(queue) {
      guard createExclusively(path) else { return false }
      do {
        try fill(path)
        return true
      } catch {
        LocalAssetStore.discard([path], [])
        return false
      }
    }
  }

  public func pathOf(_ name: String) -> String? { fileNamed(name) }

  private func fileNamed(_ name: String) -> String? {
    let isInside = nameOf(name) == name && (LocalAssetStore.isImage(name) || isServiceFileName(name))
    guard let folder = folder, isInside else { return nil }
    return "\(folder)/\(name)"
  }

  private static func status(of opened: AssetLocation) -> AssetFolderStatus {
    let folder = opened.folder
    let exists = isFolder(folder)
    if !exists && !isFolder(opened.path) { return unavailable(opened) }
    return AssetFolderStatus(
      path: folder, imageCount: exists ? imagesIn(folder).count : 0,
      fileCount: exists ? filesIn(entriesIn(folder), folder).count : 0)
  }

  private static func copyFiles(_ source: AssetLocation, _ target: AssetLocation, _ onProgress: @escaping (Double) -> Void)
    -> AssetCopy?
  {
    var created: [String] = []
    var createdFolders: [String] = []
    do {
      let sourceFolder = source.folder
      try createFolders(target) { createdFolders.append($0) }
      let targetFolder = target.folder
      let hasSource = isFolder(sourceFolder)
      let oldPath = realPathOf(sourceFolder)
      let newPath = realPathOf(targetFolder)
      if newPath.starts(withLiteral: "\(oldPath)/") { throw FileCopyError() }
      let isSame = hasSource && oldPath == newPath
      let entries = isSame || !hasSource ? [] : entriesIn(sourceFolder)
      let files = filesIn(entries, sourceFolder)
      var newNames: [String: String] = [:]
      for file in files {
        let copy = try copyWithoutReplacing("\(sourceFolder)/\(file)", targetFolder) { created.append($0) }
        newNames[file] = copy.name
        let progress = Double(newNames.count) / Double(files.count)
        DispatchQueue.main.async { onProgress(progress) }
      }
      let parent = (sourceFolder as NSString).deletingLastPathComponent
      return AssetCopy(
        from: sourceFolder, to: targetFolder, newNames: newNames, created: created, createdFolders: createdFolders,
        removableFolders: hasSource && !isSame
          ? [sourceFolder, parent].filter { $0.starts(withLiteral: "\(source.path)/") } : [],
        hasSubfolders: entries.contains { isFolder("\(sourceFolder)/\($0)") })
    } catch {
      discard(created, createdFolders)
      return nil
    }
  }

  private static func realPathOf(_ folder: String) -> String {
    (folder as NSString).resolvingSymlinksInPath
  }

  private static func createFolders(_ location: AssetLocation, onCreated: ((String) -> Void)? = nil) throws {
    let folder = location.folder
    for directory in [(folder as NSString).deletingLastPathComponent, folder] where !isFolder(directory) {
      try FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: false)
      onCreated?(directory)
    }
  }

  private static func discard(_ files: [String], _ folders: [String]) {
    for entry in files + folders.reversed() { try? removeEntry(entry) }
  }

  private static func entriesIn(_ folder: String) -> [String] {
    (try? FileManager.default.contentsOfDirectory(atPath: folder)) ?? []
  }

  private static func filesIn(_ entries: [String], _ folder: String) -> [String] {
    entries.filter { $0 != finderFile && isFile("\(folder)/\($0)") }
  }

  private static func imagesIn(_ folder: String) -> [StoredImage] {
    entriesIn(folder).filter { isImage($0) && isFile("\(folder)/\($0)") }
      .map { StoredImage(name: $0, path: "\(folder)/\($0)") }
      .enumerated().sorted { one, other in
        let order = one.element.name.lowercased().compareCodeUnits(other.element.name.lowercased())
        return order != 0 ? order < 0 : one.offset < other.offset
      }.map { $0.element }
  }

  private static func isImage(_ name: String) -> Bool {
    !name.starts(withLiteral: ".") && !isServiceFileName(name)
      && extensions.contains { name.lowercased().hasSuffix($0) }
  }

  private static func isFolder(_ path: String) -> Bool {
    var isDirectory: ObjCBool = false
    return FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory) && isDirectory.boolValue
  }

  private static func isFile(_ path: String) -> Bool {
    var isDirectory: ObjCBool = false
    return FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory) && !isDirectory.boolValue
  }

  private static func unavailable(_ location: AssetLocation?) -> AssetFolderStatus {
    AssetFolderStatus(path: location?.folder ?? "")
  }
}
