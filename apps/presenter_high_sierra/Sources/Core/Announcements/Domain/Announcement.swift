public struct Announcement: Hashable {
  public static let module = "announcements"

  public let id: String
  public let title: String
  public let text: String

  public init(id: String, title: String, text: String) {
    self.id = id
    self.title = title
    self.text = text
  }

  public func toProjectable() -> ProjectableContent {
    ProjectableContent(
      origin: ContentOrigin(module: Announcement.module, id: id), title: title, fragments: lineFragments(text))
  }
}
