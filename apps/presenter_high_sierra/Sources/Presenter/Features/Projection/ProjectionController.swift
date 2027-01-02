import Foundation
import Core

public typealias LiveChange = (_ live: ProjectableContent, _ shown: Fragment) -> (content: ProjectableContent, fragmentId: String)?

public func changedLive(_ projection: ProjectionState, _ origin: ContentOrigin, _ change: LiveChange) -> ProjectionState? {
  guard let liveContent = projection.liveContent, let liveFragment = projection.liveFragment, liveContent.origin == origin,
    let next = change(liveContent, liveFragment)
  else { return nil }
  let changed = applyCommand(projection, .replace(content: next.content, fragmentId: next.fragmentId))
  return changed == projection ? nil : changed
}

public final class ProjectionController {
  public let store = Store(ProjectionState())

  public init() {}

  public var state: ProjectionState { store.value }

  public func restore(_ saved: ProjectionState) {
    guard state == ProjectionState() else { return }
    store.set(saved)
  }

  public func project(_ content: ProjectableContent, _ fragment: Fragment) { apply(.project(content: content, fragmentId: fragment.id)) }

  public func replace(_ content: ProjectableContent, _ fragmentId: String) { apply(.replace(content: content, fragmentId: fragmentId)) }

  public func update(_ origin: ContentOrigin, _ change: LiveChange) {
    if let next = changedLive(state, origin, change) { store.set(next) }
  }

  public func next() { apply(.next()) }
  public func previous() { apply(.previous()) }
  public func clear() { apply(.clear()) }

  public func toggleMode(_ mode: ProjectionMode) { apply(.setMode(state.mode == mode ? .normal : mode)) }

  private func apply(_ command: ProjectionCommand) {
    let next = applyCommand(state, command)
    if next != state { store.set(next) }
  }
}
