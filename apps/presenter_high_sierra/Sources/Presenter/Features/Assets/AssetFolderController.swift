import Foundation
import Core

public enum MoveOutcome {
  case moved, keptPrevious, failed
}

public final class AssetFolderController {
  public let store = Store<AssetFolderStatus?>(nil)
  public let assets: AssetStore
  private let settings: SettingsController
  public private(set) var ready: Deferred<Void> = .value(())
  public var onOpened: (() -> Void)?

  public init(assets: AssetStore, settings: SettingsController) {
    self.assets = assets
    self.settings = settings
    ready = settings.ready.then { [weak self] _ -> Deferred<Void> in
      guard let self = self else { return .value(()) }
      return self.open(self.settings.state.assetLocation)
    }
  }

  public var state: AssetFolderStatus? { store.value }

  public func open(_ location: AssetLocation?) -> Deferred<Void> {
    assets.open(location).map { [weak self] status in
      self?.store.set(status)
      self?.onOpened?()
    }
  }
}

public final class AssetFolderMove {
  private let folder: AssetFolderController
  private let settings: SettingsController
  private let backgroundImage: BackgroundImageController
  private let backgroundGroup: BackgroundGroupController
  private let songBackgrounds: SongBackgroundsController
  private let songRotations: SongRotations

  public init(
    folder: AssetFolderController, settings: SettingsController, backgroundImage: BackgroundImageController,
    backgroundGroup: BackgroundGroupController, songBackgrounds: SongBackgroundsController, songRotations: SongRotations
  ) {
    self.folder = folder
    self.settings = settings
    self.backgroundImage = backgroundImage
    self.backgroundGroup = backgroundGroup
    self.songBackgrounds = songBackgrounds
    self.songRotations = songRotations
  }

  public func startIn(_ next: AppSettings) -> Deferred<Bool> {
    settings.apply(next).then { [weak self] isSaved -> Deferred<Bool> in
      guard let self = self else { return .value(isSaved) }
      return self.folder.open(next.assetLocation)
        .then { [weak self] _ in self?.backgroundImage.retry() ?? .value(()) }
        .map { [weak self] _ in
          self?.songRotations.reset()
          return isSaved
        }
    }
  }

  public func moveTo(_ next: AppSettings, onProgress: @escaping (Double) -> Void) -> Deferred<MoveOutcome> {
    let previous = settings.state
    let assets = folder.assets
    return assets.copy(from: previous.assetLocation, to: next.assetLocation, onProgress: onProgress)
      .then { [weak self] copy -> Deferred<MoveOutcome> in
        guard let self = self, let copy = copy else { return .value(.failed) }
        return self.settings.apply(next).then { [weak self] isSaved -> Deferred<MoveOutcome> in
          guard let self = self else { return .value(.failed) }
          guard isSaved else {
            return self.settings.apply(previous).then { _ in assets.undo(copy) }.map { .failed }
          }
          return self.folder.open(next.assetLocation).then { [weak self] _ -> Deferred<Void> in
            guard let self = self else { return .value(()) }
            self.backgroundImage.rename(copy.newNames)
            self.backgroundGroup.rename(copy.newNames)
            return self.songBackgrounds.rename(copy.newNames)
          }.then { _ in assets.removeOriginals(copy) }.map { $0 ? .moved : .keptPrevious }
        }
      }
  }
}
