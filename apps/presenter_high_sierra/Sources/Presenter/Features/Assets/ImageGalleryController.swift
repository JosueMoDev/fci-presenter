import CoreGraphics
import Core
import Foundation

public final class ImageGalleryController {
  private static let testSize = CGSize(width: 64, height: 64)

  public let store = Store<[StoredImage]?>(nil)
  public let isLoading = Store(true)
  private let assets: AssetStore
  private let folderReady: () -> Deferred<Void>

  public init(assets: AssetStore, folderReady: @escaping () -> Deferred<Void>) {
    self.assets = assets
    self.folderReady = folderReady
  }

  public func load() {
    isLoading.set(true)
    let assets = self.assets
    folderReady().then { _ in assets.images() }.onValue { [weak self] images in
      self?.store.set(images)
      self?.isLoading.set(false)
    }
  }

  public func add(_ files: [URL]) -> Deferred<[String]> {
    let assets = self.assets
    let steps = files.map { file in
      { () -> Deferred<String?> in
        ImageGalleryController.isReadable(file).then { isReadable -> Deferred<String?> in
          guard isReadable else { return .value(file.lastPathComponent) }
          return assets.add(file.path).map { $0 == nil ? file.lastPathComponent : nil }
        }
      }
    }
    return Deferred.sequence(steps).then { [weak self] rejected in
      (self?.refresh() ?? .value(())).map { _ in rejected.compactMap { $0 } }
    }
  }

  public func delete(_ image: StoredImage) -> Deferred<Bool> {
    assets.delete(image.name).then { [weak self] isDeleted in (self?.refresh() ?? .value(())).map { _ in isDeleted } }
  }

  private func refresh() -> Deferred<Void> {
    assets.images().map { [weak self] images in self?.store.set(images) }
  }

  private static func isReadable(_ file: URL) -> Deferred<Bool> {
    Deferred.on(.global(qos: .userInitiated)) {
      PictureCodec.decode(try Data(contentsOf: file), within: testSize) != nil
    }.recover { _ in false }
  }
}
