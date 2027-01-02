import Foundation
import Core

open class ImageRotation {
  public let store = Store<BackgroundGroup?>(nil)
  public let images: BackgroundImageController
  private var random = SystemRandomNumberGenerator()
  private var pending: [String] = []
  private let timer = Later()
  private var turn = 0
  public private(set) var isChoosing = false

  public init(images: BackgroundImageController) {
    self.images = images
  }

  open var isHeld: Bool { false }

  public var state: BackgroundGroup? { store.value }

  public func cancelTurns() { timer.cancel() }

  @discardableResult
  public func use(_ group: BackgroundGroup) -> Deferred<Bool> {
    let turn = startChoice()
    return showNext(group, turn, pending: []).map { [weak self] next in
      guard let self = self, self.isCurrent(turn) else { return false }
      if let next = next {
        self.pending = next
        self.store.set(group)
      }
      self.isChoosing = false
      self.schedule()
      return next != nil
    }
  }

  @discardableResult
  public func useOnly(_ name: String) -> Deferred<Bool> {
    let turn = startChoice()
    return images.use(name).map { [weak self] isShown in
      guard let self = self, self.isCurrent(turn) else { return false }
      if isShown { self.store.set(nil) }
      self.isChoosing = false
      self.schedule()
      return isShown
    }
  }

  open func end() {
    _ = startTurn()
    isChoosing = false
    pending = []
    store.set(nil)
  }

  @discardableResult
  public func restore(_ group: BackgroundGroup, _ shown: String) -> Deferred<Void> {
    let turn = startChoice()
    store.set(group)
    return images.restore(shown).then { [weak self] _ -> Deferred<Void> in
      guard let self = self, self.isCurrent(turn) else { return .value(()) }
      self.isChoosing = false
      if self.images.state?.image == nil { return self.advance() }
      self.schedule()
      return .value(())
    }
  }

  public func rename(_ newNames: [String: String]) {
    pending = pending.map { newNames[$0] ?? $0 }
    store.set(state?.renamed(newNames))
  }

  public func restartTurn() {
    _ = startTurn()
    schedule()
  }

  @discardableResult
  public func advance() -> Deferred<Void> {
    guard let group = state else { return .value(()) }
    let turn = startTurn()
    return showNext(group, turn, pending: pending, shown: images.state?.name).map { [weak self] next in
      guard let self = self, self.isCurrent(turn) else { return }
      if let next = next { self.pending = next }
      self.schedule()
    }
  }

  private func showNext(_ group: BackgroundGroup, _ turn: Int, pending: [String], shown: String? = nil, failed: Set<String> = [])
    -> Deferred<[String]?>
  {
    guard isCurrent(turn) else { return .value(nil) }
    let draw = drawImage(images: group.images.filter { !failed.contains($0) }, pending: pending, shown: shown, random: &random)
    guard let image = draw.image else { return .value(nil) }
    return images.use(image).then { [weak self] isShown -> Deferred<[String]?> in
      guard let self = self else { return .value(nil) }
      if isShown { return .value(draw.pending) }
      return self.showNext(group, turn, pending: draw.pending, shown: shown, failed: failed.union([image]))
    }
  }

  private func startChoice() -> Int {
    isChoosing = true
    return startTurn()
  }

  private func startTurn() -> Int {
    timer.cancel()
    turn += 1
    return turn
  }

  private func schedule() {
    guard let duration = state?.pace.duration, !isHeld else { return }
    timer.run(after: duration) { [weak self] in self?.advance() }
  }

  private func isCurrent(_ turn: Int) -> Bool { turn == self.turn }
}

public final class BackgroundGroupController: ImageRotation {
  private let projection: ProjectionController
  private var lastSong: ContentOrigin?
  private var changes: Changes<ProjectionState>?

  public init(images: BackgroundImageController, projection: ProjectionController) {
    self.projection = projection
    super.init(images: images)
    lastSong = liveSongIn(projection.state)
    changes = Changes(projection.store) { [weak self] before, after in self?.follow(before, after) }
  }

  public override var isHeld: Bool { projection.state.coversBackground }

  private func follow(_ before: ProjectionState, _ after: ProjectionState) {
    let song = liveSongIn(after)
    let isNewSong = song != nil && song != lastSong
    lastSong = song ?? lastSong
    guard let group = state, !isChoosing else { return }
    if isNewSong && group.pace == .eachSong {
      advance()
    } else if before.coversBackground != after.coversBackground {
      restartTurn()
    }
  }
}
