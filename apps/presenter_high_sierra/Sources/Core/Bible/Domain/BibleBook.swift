public enum Testament: String {
  case old, newer
}

public struct BibleBook: Hashable {
  public let id: String
  public let name: String
  public let testament: Testament
  public let chapterCount: Int

  public init(id: String, name: String, testament: Testament, chapterCount: Int) {
    self.id = id
    self.name = name
    self.testament = testament
    self.chapterCount = chapterCount
  }
}
