public enum ProjectionCommand: Hashable {
  case project(content: ProjectableContent, fragmentId: String, origin: CommandOrigin = .operator)
  case replace(content: ProjectableContent, fragmentId: String, origin: CommandOrigin = .operator)
  case next(origin: CommandOrigin = .operator)
  case previous(origin: CommandOrigin = .operator)
  case setMode(ProjectionMode, origin: CommandOrigin = .operator)
  case clear(origin: CommandOrigin = .operator)

  public static var next: ProjectionCommand { .next() }
  public static var previous: ProjectionCommand { .previous() }
  public static var clear: ProjectionCommand { .clear() }
}
