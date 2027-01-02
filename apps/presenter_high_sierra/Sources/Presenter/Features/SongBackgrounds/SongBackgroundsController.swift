import Foundation
import Core

public enum SongBackgroundKind: CaseIterable {
  case motion, media, none

  public var label: String {
    switch self {
    case .motion: return "Animación"
    case .media: return "Media"
    case .none: return "Ninguno"
    }
  }

  public static func of(_ background: SongBackground?) -> SongBackgroundKind {
    switch background {
    case .some(.motion): return .motion
    case .some(.images): return .media
    case .none: return .none
    }
  }
}

public final class SongBackgroundsController {
  public let store = Store([String: SongBackground]())
  private let songs: SongRepository
  private var changed: Set<String> = []

  public init(songs: SongRepository) {
    self.songs = songs
    songs.backgrounds().onValue { [weak self] saved in
      guard let self = self else { return }
      var merged = saved.filter { !self.changed.contains($0.key) }
      for (id, background) in self.state { merged[id] = background }
      self.store.set(merged)
    }
  }

  public var state: [String: SongBackground] { store.value }

  public func choose(_ songId: String, _ background: SongBackground?) -> Deferred<Bool> {
    save([songId: background]).map { [weak self] isSaved in
      guard isSaved, let self = self else { return false }
      self.changed.insert(songId)
      var next = self.state
      next[songId] = background
      self.store.set(next)
      return true
    }
  }

  @discardableResult
  public func rename(_ newNames: [String: String]) -> Deferred<Void> {
    let renamed = state.mapValues { $0.renamed(newNames) }
    store.set(renamed)
    return save(renamed.mapValues { Optional($0) }).ignoringValue()
  }

  private func save(_ backgrounds: [String: SongBackground?]) -> Deferred<Bool> {
    songs.saveBackgrounds(backgrounds).map { true }.recover { _ in false }
  }
}
