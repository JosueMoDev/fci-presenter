public struct ProjectableContent: Hashable {
  public let origin: ContentOrigin
  public let title: String
  public let fragments: [Fragment]
  public let interval: SlideInterval?

  public init(
    origin: ContentOrigin, title: String, fragments: [Fragment], interval: SlideInterval? = nil
  ) {
    self.origin = origin
    self.title = title
    self.fragments = fragments
    self.interval = interval
  }

  public var passesAlone: Bool { interval != nil && fragments.count > 1 }

  public func keeping(_ shown: Fragment) -> ProjectableContent {
    with(fragments: fragments.map { $0.id == shown.id ? shown : $0 })
  }

  public func with(
    origin: ContentOrigin? = nil,
    title: String? = nil,
    fragments: [Fragment]? = nil,
    interval: SlideInterval?? = nil
  ) -> ProjectableContent {
    ProjectableContent(
      origin: origin ?? self.origin,
      title: title ?? self.title,
      fragments: fragments ?? self.fragments,
      interval: interval ?? self.interval)
  }
}
