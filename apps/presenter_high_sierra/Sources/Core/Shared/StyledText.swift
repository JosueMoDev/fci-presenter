public enum TextFormat: String, CaseIterable {
  case bold
  case italic
  case highlight
}

public struct TextRun: Equatable {
  public let text: String
  public let formats: Set<TextFormat>
}

public struct TextMark: Hashable {
  public let format: TextFormat
  public let start: Int
  public let end: Int

  public init(format: TextFormat, start: Int, end: Int) {
    self.format = format
    self.start = start
    self.end = end
  }
}

public struct StyledText: Hashable {
  public let text: String
  public let marks: [TextMark]

  public init(_ text: String, marks: [TextMark] = []) {
    self.text = text
    self.marks = marks
  }

  public static let empty = StyledText("")

  public static func fromJson(_ json: JSON?) -> StyledText {
    guard let text = json?["text"]?.string else { return .empty }
    return StyledText(text, marks: marksFromJson(json?["marks"], length: text.length))
  }

  public static func marksFromJson(_ json: JSON?, length: Int) -> [TextMark] {
    guard let marks = json?.array else { return [] }
    return marks.compactMap { mark in
      guard let name = mark["format"]?.string, let start = mark["start"]?.int,
        let end = mark["end"]?.int, start >= 0, start < end, end <= length,
        let format = TextFormat(rawValue: name)
      else { return nil }
      return TextMark(format: format, start: start, end: end)
    }
  }

  public static func marksToJson(_ marks: [TextMark]) -> JSON {
    .array(marks.map { ["format": .string($0.format.rawValue), "start": .int($0.start), "end": .int($0.end)] })
  }

  public func toJson() -> JSON {
    var json: [String: JSON] = ["text": .string(text)]
    if !marks.isEmpty { json["marks"] = StyledText.marksToJson(marks) }
    return .object(json)
  }

  public var isBlank: Bool { text.isBlank }

  public var trimmed: StyledText {
    let start = text.length - text.trimmedLeft().length
    return isBlank ? .empty : part(start, start + text.trimmed().length)
  }

  public var runs: [TextRun] {
    let formats = self.formats
    let units = Array(text.utf16)
    var runs: [TextRun] = []
    var start = 0
    var index = 1
    while index <= units.count {
      if index < units.count && formats[index] == formats[start] {
        index += 1
        continue
      }
      runs.append(TextRun(text: String(decoding: units[start..<index], as: UTF16.self), formats: formats[start]))
      start = index
      index += 1
    }
    return runs
  }

  public func formatsIn(_ start: Int, _ end: Int) -> Set<TextFormat> {
    if text.isEmpty { return [] }
    let formats = self.formats
    if start == end { return formats[start == 0 ? 0 : start - 1] }
    return formats[start..<end].dropFirst().reduce(formats[start]) { $0.intersection($1) }
  }

  public func toggled(_ format: TextFormat, _ start: Int, _ end: Int) -> StyledText {
    let isOn = formatsIn(start, end).contains(format)
    return StyledText.styled(
      text,
      formats.enumerated().map { index, formats in
        if index < start || index >= end { return formats }
        return isOn ? formats.subtracting([format]) : formats.union([format])
      })
  }

  public func edited(_ written: String, caret: Int? = nil, typing: Set<TextFormat>? = nil) -> StyledText {
    let old = Array(text.utf16)
    let new = Array(written.utf16)
    let kept = keptAtEnd(new, caret)
    let most = min(old.count, new.count) - kept
    var start = 0
    while start < most && new[start] == old[start] {
      start += 1
    }
    let formats = self.formats
    let added = typing ?? (start == 0 ? [] : formats[start - 1])
    let middle = max(0, new.count - kept - start)
    return StyledText.styled(
      written,
      Array(formats.prefix(start)) + Array(repeating: added, count: middle)
        + Array(formats.dropFirst(old.count - kept)))
  }

  private func keptAtEnd(_ written: [UInt16], _ caret: Int?) -> Int {
    let old = Array(text.utf16)
    if let caret = caret {
      let afterCaret = written.count - caret
      if caret >= 0 && afterCaret >= 0 && afterCaret <= old.count
        && Array(written[caret...]) == Array(old[(old.count - afterCaret)...])
      {
        return afterCaret
      }
    }
    var kept = 0
    while kept < min(old.count, written.count)
      && written[written.count - 1 - kept] == old[old.count - 1 - kept]
    {
      kept += 1
    }
    return kept
  }

  public func part(_ start: Int, _ end: Int? = nil) -> StyledText {
    let last = end ?? text.length
    return StyledText.styled(text.substring(start, last), Array(formats[start..<last]))
  }

  public func joinedWith(_ other: StyledText) -> StyledText {
    StyledText.styled(text + other.text, formats + other.formats)
  }

  private var formats: [Set<TextFormat>] {
    (0..<text.length).map { index in
      Set(marks.filter { index >= $0.start && index < $0.end }.map { $0.format })
    }
  }

  private static func styled(_ text: String, _ formats: [Set<TextFormat>]) -> StyledText {
    StyledText(text, marks: TextFormat.allCases.flatMap { marksOf($0, formats) })
  }

  private static func marksOf(_ format: TextFormat, _ formats: [Set<TextFormat>]) -> [TextMark] {
    var marks: [TextMark] = []
    var start: Int?
    for index in 0...formats.count {
      let isOn = index < formats.count && formats[index].contains(format)
      if isOn {
        if start == nil { start = index }
      } else if let begun = start {
        marks.append(TextMark(format: format, start: begun, end: index))
        start = nil
      }
    }
    return marks
  }
}
