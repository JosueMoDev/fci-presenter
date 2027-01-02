import Foundation
import Core
import CoreGraphics

public struct ShownBackground: Equatable {
  public let image: CGImage?
  public let imageName: String?
  public let fades: Bool
  public let motion: MotionBackground?
}

public final class SongRotation: ImageRotation {
  public let songId: String
  private let liveLines: () -> Set<String?>
  private var lines: Set<String?>

  public init(songId: String, group: BackgroundGroup?, images: BackgroundImageController, liveLines: @escaping () -> Set<String?>) {
    self.songId = songId
    self.liveLines = liveLines
    lines = liveLines()
    super.init(images: images)
    if let group = group {
      store.set(group)
      DispatchQueue.main.async { [weak self] in self?.show(group) }
    }
  }

  public override var isHeld: Bool { lines.isEmpty }

  public func follow() {
    let before = lines
    let after = liveLines()
    lines = after
    guard let pace = state?.pace, !isChoosing else { return }
    if pace == .eachLine && !before.isEmpty && !after.subtracting(before).isEmpty {
      advance()
    } else if before.isEmpty != after.isEmpty {
      restartTurn()
    }
  }

  private func show(_ group: BackgroundGroup) {
    use(group).onValue { [weak self] isShown in
      guard !isShown, let self = self, let first = group.images.first else { return }
      self.images.restore(first)
    }
  }
}

public final class SongRotations {
  public let live = Store([String: ShownBackground]())
  public let watched = Store([String: ShownBackground]())
  public let missing = Store(Set<String>())
  private let backgrounds: SongBackgroundsController
  private let generalImage: BackgroundImageController
  private let generalGroup: BackgroundGroupController
  private let projection: ProjectionController
  private let apart: ApartOutputsController
  private let makeImages: () -> BackgroundImageController
  private var rotations: [String: (rotation: SongRotation, group: BackgroundGroup?)] = [:]
  private var watchers: [String: Int] = [:]
  private var subscriptions: [Subscription] = []
  private var rotationSubscriptions: [String: [Subscription]] = [:]

  public init(
    backgrounds: SongBackgroundsController, generalImage: BackgroundImageController, generalGroup: BackgroundGroupController,
    projection: ProjectionController, apart: ApartOutputsController, makeImages: @escaping () -> BackgroundImageController
  ) {
    self.backgrounds = backgrounds
    self.generalImage = generalImage
    self.generalGroup = generalGroup
    self.projection = projection
    self.apart = apart
    self.makeImages = makeImages
    let refresh = { [weak self] in self?.refresh() }
    subscriptions = [
      backgrounds.store.observeChanges { _ in refresh() },
      generalImage.store.observeChanges { _ in refresh() },
      generalGroup.store.observeChanges { _ in refresh() },
      projection.store.observeChanges { [weak self] _ in self?.followLines() },
      apart.store.observeChanges { [weak self] _ in self?.followLines() },
    ]
    refresh()
  }

  public func rotationOf(_ songId: String) -> SongRotation? { rotations[songId]?.rotation }

  public func watch(_ songId: String) {
    watchers[songId, default: 0] += 1
    refresh()
  }

  public func unwatch(_ songId: String) {
    watchers[songId, default: 1] -= 1
    if watchers[songId] == 0 { watchers[songId] = nil }
    refresh()
  }

  public func reset() {
    rotations.values.forEach { $0.rotation.cancelTurns() }
    rotations = [:]
    rotationSubscriptions = [:]
    refresh()
  }

  public func shownBackground(_ songId: String?) -> ShownBackground {
    let own = songId.flatMap { backgrounds.state[$0] }
    var motion: MotionBackground?
    if case .some(.motion(let chosen, _)) = own { motion = chosen }
    if let songId = songId, own?.group != nil, let rotation = rotations[songId]?.rotation,
      let chosen = rotation.images.state, let image = chosen.image
    {
      return ShownBackground(image: image, imageName: chosen.name, fades: true, motion: motion)
    }
    let general = generalImage.state
    let fades = generalGroup.state != nil || !backgrounds.state.isEmpty
    return ShownBackground(
      image: general?.image, imageName: general?.image == nil ? nil : general?.name, fades: fades, motion: motion)
  }

  public var hasBackgroundImage: Bool {
    generalImage.state?.image != nil || live.value.values.contains { $0.image != nil }
  }

  private var liveSongs: Set<String> {
    var songs: Set<String> = []
    if let id = liveSongIn(projection.state)?.id { songs.insert(id) }
    for one in apart.state.values { if let id = liveSongIn(one.projection)?.id { songs.insert(id) } }
    return songs
  }

  private func liveLinesOf(_ songId: String) -> Set<String?> {
    var lines: Set<String?> = []
    for state in [projection.state] + apart.state.values.map({ $0.projection }) where liveSongIn(state)?.id == songId {
      lines.insert(state.liveFragment?.id)
    }
    return lines
  }

  private func followLines() {
    refresh()
    rotations.values.forEach { $0.rotation.follow() }
  }

  private func refresh() {
    let wanted = liveSongs.union(watchers.keys)
    for id in rotations.keys where !wanted.contains(id) {
      rotations[id]?.rotation.cancelTurns()
      rotations[id] = nil
      rotationSubscriptions[id] = nil
    }
    for id in wanted {
      let group = backgrounds.state[id]?.group
      if let kept = rotations[id], kept.group == group { continue }
      rotations[id]?.rotation.cancelTurns()
      let rotation = SongRotation(songId: id, group: group, images: makeImages()) { [weak self] in
        self?.liveLinesOf(id) ?? []
      }
      rotations[id] = (rotation, group)
      rotationSubscriptions[id] = [rotation.images.store.observeChanges { [weak self] _ in self?.publish() }]
    }
    publish()
  }

  private func publish() {
    var shown: [String: ShownBackground] = [:]
    for id in liveSongs { shown[id] = shownBackground(id) }
    if shown != live.value { live.set(shown) }
    var seen: [String: ShownBackground] = [:]
    for id in watchers.keys { seen[id] = shownBackground(id) }
    if seen != watched.value { watched.set(seen) }
    let lost = Set(rotations.compactMap { id, kept in kept.rotation.images.state?.isMissing == true ? id : nil })
    if lost != missing.value { missing.set(lost) }
  }
}
