public struct ProjectionState: Hashable {
  public let liveContent: ProjectableContent?
  public let liveFragment: Fragment?
  public let mode: ProjectionMode

  public init(
    liveContent: ProjectableContent? = nil, liveFragment: Fragment? = nil,
    mode: ProjectionMode = .normal
  ) {
    self.liveContent = liveContent
    self.liveFragment = liveFragment
    self.mode = mode
  }

  public init(json: JSON) throws {
    self = try projectionStateFromJson(json)
  }

  public var coversBackground: Bool {
    mode == .normal && (liveFragment?.picture != nil || liveFragment?.video != nil)
  }

  public func toJson() -> JSON { projectionStateToJson(self) }

  public func with(
    liveContent: ProjectableContent?? = nil,
    liveFragment: Fragment?? = nil,
    mode: ProjectionMode? = nil
  ) -> ProjectionState {
    ProjectionState(
      liveContent: liveContent ?? self.liveContent,
      liveFragment: liveFragment ?? self.liveFragment,
      mode: mode ?? self.mode)
  }
}
