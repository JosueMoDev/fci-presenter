import Foundation
import Core

public let generalSlideshow = ""

public final class SlideshowController {
  public let store = Store([String: Bool]())
  private let projection: ProjectionController
  private let apart: ApartOutputsController
  private let pictures: () -> PictureCache?
  private var timers: [String: Later] = [:]
  private var turns: [String: Int] = [:]
  private var paused: Set<String> = []
  private var projectionChanges: Changes<ProjectionState>?
  private var apartChanges: Changes<[String: ApartOutput]>?

  public init(projection: ProjectionController, apart: ApartOutputsController, pictures: @escaping () -> PictureCache?) {
    self.projection = projection
    self.apart = apart
    self.pictures = pictures
    projectionChanges = Changes(projection.store) { [weak self] before, after in
      self?.follow(generalSlideshow, before, after)
    }
    apartChanges = Changes(apart.store) { [weak self] before, after in
      for id in Set(before.keys).union(after.keys) {
        self?.follow(id, before[id]?.projection, after[id]?.projection)
      }
    }
    if isSlideshow(projection.state) {
      paused.insert(generalSlideshow)
      store.set([generalSlideshow: false])
    }
  }

  public var state: [String: Bool] { store.value }

  public var general: Bool? { state[generalSlideshow] }

  public func start(_ outputId: String = generalSlideshow) {
    paused.remove(outputId)
    restart(outputId)
  }

  public func hold() {
    guard isSlideshow(projectionOf(generalSlideshow)) else { return }
    paused.insert(generalSlideshow)
    restart(generalSlideshow)
  }

  public func toggle(_ outputId: String = generalSlideshow) {
    guard let shown = projectionOf(outputId), let content = shown.liveContent else { return }
    if state[outputId] ?? false {
      paused.insert(outputId)
      return restart(outputId)
    }
    paused.remove(outputId)
    if shown.liveFragment == content.fragments.last, let first = content.fragments.first {
      return project(outputId, content, first)
    }
    if shown.mode != .normal { return projection.toggleMode(shown.mode) }
    restart(outputId)
  }

  private func follow(_ outputId: String, _ before: ProjectionState?, _ after: ProjectionState?) {
    let hasSameContent = before?.liveContent?.origin == after?.liveContent?.origin
    if !hasSameContent { paused.remove(outputId) }
    let isSame =
      hasSameContent && before?.liveContent?.interval == after?.liveContent?.interval
      && before?.liveFragment == after?.liveFragment && before?.mode == after?.mode
      && isSlideshow(before) == isSlideshow(after)
    if !isSame { restart(outputId) }
  }

  private func restart(_ outputId: String) {
    timers[outputId]?.cancel()
    timers[outputId] = nil
    turns[outputId, default: 0] += 1
    let shown = projectionOf(outputId)
    guard let interval = shown?.liveContent?.interval, isSlideshow(shown) else {
      if state[outputId] != nil {
        var next = state
        next[outputId] = nil
        store.set(next)
      }
      return
    }
    let isRunning =
      !paused.contains(outputId) && shown?.mode == .normal && shown?.liveFragment != shown?.liveContent?.fragments.last
    if isRunning {
      let timer = Later()
      let turn = turns[outputId] ?? 0
      timer.run(after: interval.duration) { [weak self] in self?.advance(outputId, turn) }
      timers[outputId] = timer
    }
    if state[outputId] != isRunning {
      var next = state
      next[outputId] = isRunning
      store.set(next)
    }
  }

  private func advance(_ outputId: String, _ turn: Int) {
    let isWanted = { [weak self] in self?.turns[outputId] == turn }
    tryNext(outputId, after(outputId, projectionOf(outputId)?.liveFragment), isWanted)
  }

  private func tryNext(_ outputId: String, _ next: Fragment?, _ isWanted: @escaping () -> Bool) {
    guard let next = next else {
      paused.insert(outputId)
      return restart(outputId)
    }
    let ready: Deferred<Bool> = next.picture.map { canOpen($0, isWanted) } ?? .value(true)
    ready.onValue { [weak self] isReady in
      guard let self = self, isWanted() else { return }
      if isReady, let content = self.projectionOf(outputId)?.liveContent { return self.project(outputId, content, next) }
      self.tryNext(outputId, self.after(outputId, next), isWanted)
    }
  }

  private func canOpen(_ picture: Core.Picture, _ isWanted: @escaping () -> Bool) -> Deferred<Bool> {
    guard let cache = pictures() else { return .value(false) }
    return cache.load(picture, isWanted: isWanted).map { $0 != nil }
  }

  private func after(_ outputId: String, _ fragment: Fragment?) -> Fragment? {
    let fragments = projectionOf(outputId)?.liveContent?.fragments ?? []
    guard let index = fragments.firstIndex(where: { $0 == fragment }), index + 1 < fragments.count else { return nil }
    return fragments[index + 1]
  }

  private func project(_ outputId: String, _ content: ProjectableContent, _ fragment: Fragment) {
    if outputId == generalSlideshow {
      projection.project(content, fragment)
    } else {
      apart.project(outputId, content, fragment)
    }
  }

  private func projectionOf(_ outputId: String) -> ProjectionState? {
    outputId == generalSlideshow ? projection.state : apart.state[outputId]?.projection
  }

  private func isSlideshow(_ state: ProjectionState?) -> Bool { state?.liveContent?.passesAlone ?? false }
}
