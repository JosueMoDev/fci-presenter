import Foundation

public protocol AssetStore: AnyObject {
  func inspect(_ location: AssetLocation?) -> Deferred<AssetFolderStatus>

  func open(_ location: AssetLocation?) -> Deferred<AssetFolderStatus>

  func copy(from: AssetLocation?, to: AssetLocation?, onProgress: @escaping (Double) -> Void) -> Deferred<AssetCopy?>

  func undo(_ copy: AssetCopy) -> Deferred<Void>

  func removeOriginals(_ copy: AssetCopy) -> Deferred<Bool>

  func images() -> Deferred<[StoredImage]?>

  func read(_ name: String) -> Deferred<Data?>

  func locate(_ name: String) -> Deferred<URL?>

  func add(_ path: String) -> Deferred<String?>

  func save(_ name: String, _ bytes: Data) -> Deferred<Bool>

  func saveFile(_ name: String, from source: URL) -> Deferred<Bool>

  func delete(_ name: String) -> Deferred<Bool>
}
