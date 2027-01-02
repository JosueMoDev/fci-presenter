import Foundation
import Core
import CoreGraphics

public struct BackgroundImage: Equatable {
  public let name: String
  public let image: CGImage?
  public let isMissing: Bool
}

public final class BackgroundImageController {
  public let store = Store<BackgroundImage?>(nil)
  private let read: (String) -> Deferred<CGImage?>
  private var lastRequest = 0

  public init(assets: AssetStore, folderReady: @escaping () -> Deferred<Void>) {
    read = { name in
      folderReady().then { assets.read(name) }.then { bytes -> Deferred<CGImage?> in
        guard let bytes = bytes else { return .value(nil) }
        return OutputImages.decodeLater(bytes)
      }.recover { _ in nil }
    }
  }

  public var state: BackgroundImage? { store.value }

  @discardableResult
  public func restore(_ name: String) -> Deferred<Void> {
    store.set(BackgroundImage(name: name, image: nil, isMissing: false))
    return retry()
  }

  @discardableResult
  public func retry() -> Deferred<Void> {
    guard let name = state?.name, state?.image == nil else { return .value(()) }
    lastRequest += 1
    let request = lastRequest
    return read(name).map { [weak self] image in
      guard let self = self, request == self.lastRequest else { return }
      self.show(name, image)
    }
  }

  public func use(_ name: String) -> Deferred<Bool> {
    lastRequest += 1
    let request = lastRequest
    return read(name).map { [weak self] image in
      guard let self = self, request == self.lastRequest, let image = image else { return false }
      self.show(name, image)
      return true
    }
  }

  public func clear() {
    lastRequest += 1
    store.set(nil)
  }

  public func rename(_ newNames: [String: String]) {
    guard let current = state, let name = newNames[current.name], name != current.name else { return }
    store.set(BackgroundImage(name: name, image: current.image, isMissing: current.isMissing))
  }

  private func show(_ name: String, _ image: CGImage?) {
    store.set(BackgroundImage(name: name, image: image, isMissing: image == nil))
  }
}
