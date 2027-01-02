public struct BibleVersion: Hashable {
  public static let defaultId = "RVR1960"

  public let id: String
  public let abbreviation: String
  public let title: String
  public let publisher: String
  public let copyright: String

  public init(id: String, abbreviation: String, title: String, publisher: String = "", copyright: String = "") {
    self.id = id
    self.abbreviation = abbreviation
    self.title = title
    self.publisher = publisher
    self.copyright = copyright
  }
}
