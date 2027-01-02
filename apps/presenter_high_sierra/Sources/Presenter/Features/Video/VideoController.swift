import Foundation
import Core

public struct VideoState: Equatable {
  public var file: String?
  public var clip: VideoClip?
  public var volume: Double = 1
  public var isMuted = false

  public init() {}

  public var heardVolume: Double { isMuted ? 0 : volume }

  public static func == (one: VideoState, other: VideoState) -> Bool {
    one.file == other.file && one.clip === other.clip && one.volume == other.volume && one.isMuted == other.isMuted
  }
}

public final class VideoController {
  private static let beforeTheEnd: TimeInterval = 0.25

  public let store = Store(VideoState())
  private let projection: ProjectionController
  private let apart: ApartOutputsController
  private let locate: (String) -> Deferred<URL?>
  private var clip: VideoClip?
  private var ready: (file: String, clip: VideoClip)?
  private var isHeld = false
  private var momentSubscription: Subscription?
  private var projectionChanges: Changes<ProjectionState>?
  private var apartChanges: Changes<[String: ApartOutput]>?

  public init(
    projection: ProjectionController, apart: ApartOutputsController, assets: AssetStore, folderReady: @escaping () -> Deferred<Void>
  ) {
    self.projection = projection
    self.apart = apart
    locate = { file in folderReady().then { assets.locate(file) } }
    projectionChanges = Changes(projection.store) { [weak self] before, after in self?.onGeneralChange(before, after) }
    apartChanges = Changes(apart.store) { [weak self] before, after in self?.onApartChange(before, after) }
  }

  public var state: VideoState { store.value }

  public func canOpen(_ file: String) -> Deferred<Bool> {
    open(file).map { clip in
      clip?.dispose()
      return clip != nil
    }
  }

  public func prepare(_ file: String) -> Deferred<Bool> {
    if state.file == file && clip != nil { return .value(true) }
    return open(file).map { [weak self] opened in
      guard let opened = opened else { return false }
      guard let self = self else {
        opened.dispose()
        return false
      }
      self.forget()
      self.ready = (file, opened)
      return true
    }
  }

  public func forget() {
    ready?.clip.dispose()
    ready = nil
  }

  public func toggle() {
    guard let clip = clip else { return }
    if !isShown {
      isHeld = true
      projection.toggleMode(projection.state.mode)
      return
    }
    if clip.moment.value.isPlaying { clip.pause() } else { clip.play() }
  }

  public func seekBy(_ step: TimeInterval) {
    guard let moment = clip?.moment.value else { return }
    seekTo(moment.position + step)
  }

  public func seekTo(_ position: TimeInterval) {
    guard let clip = clip else { return }
    let last = clip.moment.value.duration - VideoController.beforeTheEnd
    clip.seekTo(max(0, min(position, last)))
  }

  public func restart() {
    seekTo(0)
    if isShown { clip?.play() }
  }

  public func changeVolume(_ volume: Double) { sound(volume: volume, isMuted: false) }

  public func toggleMute() { sound(volume: state.volume, isMuted: !state.isMuted) }

  private func sound(volume: Double, isMuted: Bool) {
    store.update {
      $0.volume = volume
      $0.isMuted = isMuted
    }
    clip?.setVolume(state.heardVolume)
  }

  private func onGeneralChange(_ before: ProjectionState, _ after: ProjectionState) {
    if let file = after.liveFragment?.video, file != before.liveFragment?.video { releaseOthers(file) }
    update()
  }

  private func onApartChange(_ before: [String: ApartOutput], _ after: [String: ApartOutput]) {
    let file = after.first { id, value in videoOf(value) != videoOf(before[id]) }.flatMap { videoOf($0.value) }
    if let file = file {
      if let general = projection.state.liveFragment?.video, general != file { projection.clear() }
      releaseOthers(file)
    }
    update()
  }

  private func releaseOthers(_ file: String) {
    for (id, one) in apart.state {
      if let other = videoOf(one), other != file { apart.release(id) }
    }
  }

  private func videoOf(_ one: ApartOutput?) -> String? { one?.projection.liveFragment?.video }

  private func update() {
    let wanted = projection.state.liveFragment?.video ?? apart.state.values.compactMap { videoOf($0) }.first
    if wanted == state.file { holdWhileHidden() } else { change(wanted) }
  }

  private var isShown: Bool {
    let general = projection.state
    return (general.mode == .normal && general.liveFragment?.video == state.file)
      || apart.state.values.contains { videoOf($0) == state.file }
  }

  private func holdWhileHidden() {
    guard let clip = clip else { return }
    if isShown {
      if isHeld { clip.play() }
      isHeld = false
    } else if clip.moment.value.isPlaying {
      isHeld = true
      clip.pause()
    }
  }

  private func change(_ file: String?) {
    let previous = clip
    momentSubscription = nil
    previous?.pause()
    clip = nil
    isHeld = false
    store.update {
      $0.file = file
      $0.clip = nil
    }
    previous?.dispose()
    guard let file = file else { return }
    if let ready = ready, ready.file == file {
      self.ready = nil
      start(file, ready.clip)
    } else {
      forget()
      load(file)
    }
  }

  private func load(_ file: String) {
    open(file).onValue { [weak self] opened in
      guard let self = self, self.state.file == file, self.clip == nil else {
        opened?.dispose()
        return
      }
      guard let opened = opened else { return self.finish(file) }
      self.start(file, opened)
    }
  }

  private func start(_ file: String, _ opened: VideoClip) {
    clip = opened
    momentSubscription = opened.moment.observeChanges { [weak self] moment in
      if moment.hasEnded, let file = self?.state.file { self?.finish(file) }
    }
    store.update { $0.clip = opened }
    opened.setVolume(state.heardVolume)
    if isShown { opened.play() } else { isHeld = true }
  }

  private func finish(_ file: String) {
    for (id, one) in apart.state where videoOf(one) == file { apart.clear(id) }
    if projection.state.liveFragment?.video == file { projection.clear() }
  }

  private func open(_ file: String) -> Deferred<VideoClip?> {
    locate(file).then { address -> Deferred<VideoClip?> in
      guard let address = address else { return .value(nil) }
      return VideoClip.open(address)
    }.recover { _ in nil }
  }
}
