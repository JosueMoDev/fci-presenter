import Core
import Foundation

final class FakeAssetStore: AssetStore {
  var files: [String: Data] = [:]
  var savedNames: [String] = []
  var deletedNames: [String] = []
  var canSave = true

  func inspect(_ location: AssetLocation?) -> Deferred<AssetFolderStatus> { .failure(StorageDown()) }

  func open(_ location: AssetLocation?) -> Deferred<AssetFolderStatus> { .failure(StorageDown()) }

  func copy(from: AssetLocation?, to: AssetLocation?, onProgress: @escaping (Double) -> Void) -> Deferred<AssetCopy?> { .value(nil) }

  func undo(_ copy: AssetCopy) -> Deferred<Void> { .value(()) }

  func removeOriginals(_ copy: AssetCopy) -> Deferred<Bool> { .value(false) }

  func images() -> Deferred<[StoredImage]?> { .value(nil) }

  func read(_ name: String) -> Deferred<Data?> { .value(files[name]) }

  func locate(_ name: String) -> Deferred<URL?> { .value(nil) }

  func add(_ path: String) -> Deferred<String?> { .value(nil) }

  func save(_ name: String, _ bytes: Data) -> Deferred<Bool> {
    savedNames.append(name)
    guard canSave else { return .value(false) }
    files[name] = bytes
    return .value(true)
  }

  func saveFile(_ name: String, from source: URL) -> Deferred<Bool> {
    savedNames.append(name)
    guard canSave, let bytes = try? Data(contentsOf: source) else { return .value(false) }
    files[name] = bytes
    return .value(true)
  }

  func delete(_ name: String) -> Deferred<Bool> {
    deletedNames.append(name)
    return .value(files.removeValue(forKey: name) != nil)
  }
}

final class FakePdf: PdfPages {
  let count: Int
  var isClosed = false

  init(_ count: Int) { self.count = count }

  func draw(_ page: Int, maxWidth: Int, maxHeight: Int) -> Deferred<PagePixels?> { .value(nil) }

  func close() -> Deferred<Void> {
    isClosed = true
    return .value(())
  }
}

final class FakePdfReader: PdfReader {
  var answer: Result<PdfPages, FileFailure> = .success(FakePdf(12))

  func open(_ bytes: Data) -> Deferred<Result<PdfPages, FileFailure>> { .value(answer) }
}

final class FakeVideoConverter: VideoConverter {
  var canDo = true
  var succeeds = true
  var converted: [(String, String)] = []

  func canConvert(_ file: String) -> Deferred<Bool> { .value(canDo) }

  func convert(_ file: String, into: String) -> Deferred<Bool> {
    converted.append((file, into))
    return .value(succeeds)
  }

  func cancel() -> Deferred<Void> {
    succeeds = false
    return .value(())
  }
}

final class IncomingFolder {
  let url: URL

  init() {
    let temporary = ProcessInfo.processInfo.environment["TMPDIR"].map { URL(fileURLWithPath: $0) }
    url = (temporary ?? FileManager.default.temporaryDirectory).appendingPathComponent("incoming-\(UUID().uuidString)")
    try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
  }

  func file(_ name: String, _ bytes: [UInt8]) -> IncomingFile {
    let place = url.appendingPathComponent(UUID().uuidString).appendingPathComponent(name)
    try? FileManager.default.createDirectory(at: place.deletingLastPathComponent(), withIntermediateDirectories: true)
    try? Data(bytes).write(to: place)
    return IncomingFile(place)
  }

  func folder(_ name: String) -> IncomingFile {
    let place = url.appendingPathComponent(UUID().uuidString).appendingPathComponent(name)
    try? FileManager.default.createDirectory(at: place, withIntermediateDirectories: true)
    return IncomingFile(place)
  }

  func missing(_ name: String) -> IncomingFile { IncomingFile(url.appendingPathComponent("gone").appendingPathComponent(name)) }

  func remove() { try? FileManager.default.removeItem(at: url) }
}
