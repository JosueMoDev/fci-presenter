public func applyCommand(_ state: ProjectionState, _ command: ProjectionCommand) -> ProjectionState {
  switch command {
  case let .project(content, fragmentId, _):
    return project(state, content, fragmentId)
  case let .replace(content, fragmentId, _):
    return project(state, content, fragmentId).with(mode: state.mode)
  case .next:
    return move(state, by: 1)
  case .previous:
    return move(state, by: -1)
  case let .setMode(mode, _):
    return state.with(mode: mode)
  case .clear:
    return ProjectionState()
  }
}

private func project(_ state: ProjectionState, _ content: ProjectableContent, _ fragmentId: String)
  -> ProjectionState
{
  guard let index = content.fragments.firstIndex(where: { $0.id == fragmentId }) else {
    return state
  }
  return ProjectionState(liveContent: content, liveFragment: content.fragments[index])
}

private func move(_ state: ProjectionState, by step: Int) -> ProjectionState {
  guard let content = state.liveContent, let liveFragment = state.liveFragment else { return state }
  let target = (content.fragments.firstIndex(of: liveFragment) ?? -1) + step
  guard target >= 0 && target < content.fragments.count else { return state }
  return ProjectionState(liveContent: content, liveFragment: content.fragments[target])
}
