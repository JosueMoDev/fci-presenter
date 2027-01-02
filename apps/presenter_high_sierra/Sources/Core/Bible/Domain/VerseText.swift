public struct VerseText: Hashable {
  public let verse: Int
  public let label: String
  public let text: String

  public init(verse: Int, label: String, text: String) {
    self.verse = verse
    self.label = label
    self.text = text
  }

  public var lastVerse: Int {
    Int(label.components(separatedBy: "-").last ?? "") ?? verse
  }

  public func covers(_ number: Int) -> Bool { number >= verse && number <= lastVerse }

  public func with(text: String) -> VerseText { VerseText(verse: verse, label: label, text: text) }
}

public struct ChapterBlock: Hashable {
  public let heading: String
  public let verses: [VerseText]

  public init(heading: String = "", verses: [VerseText] = []) {
    self.heading = heading
    self.verses = verses
  }
}

public func versesOf(_ blocks: [ChapterBlock]) -> [VerseText] {
  var order: [Int] = []
  var joined: [Int: VerseText] = [:]
  for part in blocks.flatMap({ $0.verses }) {
    if let previous = joined[part.verse] {
      joined[part.verse] = previous.with(text: "\(previous.text) \(part.text)")
    } else {
      order.append(part.verse)
      joined[part.verse] = part
    }
  }
  return order.compactMap { joined[$0] }
}
