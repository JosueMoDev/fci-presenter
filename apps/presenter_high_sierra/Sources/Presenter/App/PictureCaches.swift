import Core
import CoreGraphics
import Foundation

public final class PictureCaches {
  private static let smallest = CGSize(width: 1280, height: 720)
  private static let largest = CGSize(width: 3840, height: 2160)
  private static let thumbnail = CGSize(width: 480, height: 270)
  private static let thumbnailCount = 60

  public let store: Store<PictureCache?>
  public let thumbnails: PictureCache
  private let makeLoad: (CGSize) -> (Core.Picture) -> Deferred<CGImage?>
  private var size: CGSize
  private var subscription: Subscription?

  public init(outputs: OutputsController, assets: AssetStore, reader: PdfReader, folderReady: @escaping () -> Deferred<Void>) {
    makeLoad = { within in
      let loader = PictureLoader(read: { name in assets.read(name) }, reader: reader)
      return { picture in folderReady().then { loader.load(picture, within: within) } }
    }
    size = PictureCaches.sizeFor(outputs.state)
    thumbnails = PictureCache(load: makeLoad(PictureCaches.thumbnail), capacity: PictureCaches.thumbnailCount)
    store = Store(PictureCache(load: makeLoad(size)))
    subscription = outputs.store.observeChanges { [weak self] state in self?.resize(PictureCaches.sizeFor(state)) }
  }

  public var general: PictureCache? { store.value }

  private func resize(_ next: CGSize) {
    guard next != size else { return }
    size = next
    general?.dispose()
    store.set(PictureCache(load: makeLoad(next)))
  }

  private static func sizeFor(_ outputs: OutputsState) -> CGSize {
    let width = CGFloat(outputs.connected.map { $0.width }.max() ?? 0)
    let height = CGFloat(outputs.connected.map { $0.height }.max() ?? 0)
    return CGSize(
      width: min(max(width, smallest.width), largest.width), height: min(max(height, smallest.height), largest.height))
  }
}
