import Foundation
import Core

public struct ApartOutput: Equatable {
  public let outputName: String
  public let projection: ProjectionState
}

public final class ApartOutputsController {
  public let store = Store([String: ApartOutput]())
  private let outputs: OutputsController
  private var subscription: Subscription?

  public init(outputs: OutputsController) {
    self.outputs = outputs
    subscription = outputs.store.observeChanges { [weak self] state in self?.releaseLost(state) }
  }

  public var state: [String: ApartOutput] { store.value }

  public func projectionOf(_ outputId: String, main: ProjectionState) -> ProjectionState {
    state[outputId]?.projection ?? main
  }

  public func project(_ outputId: String, _ content: ProjectableContent, _ fragment: Fragment) {
    guard let output = outputs.state.projecting.first(where: { $0.id == outputId }) else { return }
    var next = state
    next[outputId] = ApartOutput(
      outputName: output.name, projection: applyCommand(ProjectionState(), .project(content: content, fragmentId: fragment.id)))
    store.set(next)
  }

  public func replace(_ content: ProjectableContent) {
    for (id, apart) in state {
      guard let fragment = apart.projection.liveFragment, apart.projection.liveContent?.origin == content.origin else { continue }
      apply(id, .replace(content: content, fragmentId: fragment.id))
    }
  }

  public func changeInterval(_ origin: ContentOrigin, _ interval: SlideInterval?) {
    for (id, apart) in state {
      guard let liveFragment = apart.projection.liveFragment, let liveContent = apart.projection.liveContent,
        liveContent.origin == origin
      else { continue }
      apply(id, .replace(content: liveContent.with(interval: .some(interval)), fragmentId: liveFragment.id))
    }
  }

  public func update(_ origin: ContentOrigin, _ change: LiveChange) {
    for (id, apart) in state {
      guard let next = changedLive(apart.projection, origin, change) else { continue }
      var all = state
      all[id] = ApartOutput(outputName: apart.outputName, projection: next)
      store.set(all)
    }
  }

  public func next(_ outputId: String) { apply(outputId, .next()) }
  public func previous(_ outputId: String) { apply(outputId, .previous()) }
  public func clear(_ outputId: String) { apply(outputId, .clear()) }

  public func release(_ outputId: String) {
    var next = state
    next[outputId] = nil
    store.set(next)
  }

  public func releaseAll() { store.set([:]) }

  private func apply(_ outputId: String, _ command: ProjectionCommand) {
    guard let apart = state[outputId] else { return }
    var next = state
    next[outputId] = ApartOutput(outputName: apart.outputName, projection: applyCommand(apart.projection, command))
    store.set(next)
  }

  private func releaseLost(_ outputs: OutputsState) {
    let kept = state.filter { outputId, apart in
      outputs.openIds.contains(outputId)
        && outputs.connected.allSatisfy { $0.id != outputId || $0.name == apart.outputName }
    }
    if kept.count != state.count { store.set(kept) }
  }
}
