import Foundation

extension String {
  public var length: Int { utf16.count }

  public func codeUnit(at index: Int) -> UInt16 {
    utf16[utf16.index(utf16.startIndex, offsetBy: index)]
  }

  public func substring(_ start: Int, _ end: Int? = nil) -> String {
    let units = Array(utf16)
    let last = end ?? units.count
    return String(decoding: units[start..<last], as: UTF16.self)
  }

  public func indexOf(_ other: String, from start: Int = 0) -> Int {
    let source = self as NSString
    guard start <= source.length else { return -1 }
    let found = source.range(
      of: other, options: .literal, range: NSRange(location: start, length: source.length - start))
    return found.location == NSNotFound ? -1 : found.location
  }

  public func contains(literal other: String) -> Bool {
    other.isEmpty || indexOf(other) >= 0
  }

  public func starts(withLiteral prefix: String) -> Bool {
    utf16.starts(with: prefix.utf16)
  }

  public func ends(withLiteral suffix: String) -> Bool {
    utf16.reversed().starts(with: suffix.utf16.reversed())
  }

  public func isCodeUnitEqual(to other: String) -> Bool {
    utf16.elementsEqual(other.utf16)
  }

  public func compareCodeUnits(_ other: String) -> Int {
    var mine = utf16.makeIterator()
    var theirs = other.utf16.makeIterator()
    while true {
      switch (mine.next(), theirs.next()) {
      case (nil, nil): return 0
      case (nil, _): return -1
      case (_, nil): return 1
      case let (one?, two?):
        if one != two { return one < two ? -1 : 1 }
      }
    }
  }

  public func trimmed() -> String {
    trimmingCharacters(in: .whitespacesAndNewlines)
  }

  public func trimmedLeft() -> String {
    guard let first = firstIndex(where: { !$0.isDartWhitespace }) else { return "" }
    return String(self[first...])
  }

  public func trimmedRight() -> String {
    guard let last = lastIndex(where: { !$0.isDartWhitespace }) else { return "" }
    return String(self[...last])
  }

  public var isBlank: Bool { trimmed().isEmpty }
}

extension Character {
  var isDartWhitespace: Bool {
    unicodeScalars.allSatisfy { CharacterSet.whitespacesAndNewlines.contains($0) }
  }
}

extension Array {
  public subscript(safe index: Int) -> Element? {
    index >= 0 && index < count ? self[index] : nil
  }
}
