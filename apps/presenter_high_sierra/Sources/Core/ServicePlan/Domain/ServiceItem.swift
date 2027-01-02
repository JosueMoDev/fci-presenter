public struct ServiceItem: Hashable {
  public let section: ServiceSection
  public let content: ProjectableContent

  public init(section: ServiceSection, content: ProjectableContent) {
    self.section = section
    self.content = content
  }

  public static func inItsSection(_ content: ProjectableContent) -> ServiceItem {
    ServiceItem(section: ServiceSection.of(content.origin), content: content)
  }

  public func with(content: ProjectableContent) -> ServiceItem { ServiceItem(section: section, content: content) }
}
