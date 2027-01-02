import Foundation

public struct PatternMatch {
  public let start: Int
  public let end: Int
  private let groups: [String?]

  init(_ result: NSTextCheckingResult, in text: NSString) {
    start = result.range.location
    end = result.range.location + result.range.length
    groups = (0..<result.numberOfRanges).map { index in
      let range = result.range(at: index)
      return range.location == NSNotFound ? nil : text.substring(with: range)
    }
  }

  public subscript(group: Int) -> String? {
    group < groups.count ? groups[group] : nil
  }
}

public struct TextPattern {
  private let expression: NSRegularExpression?

  public init(_ pattern: String, ignoringCase: Bool = false) {
    expression = try? NSRegularExpression(
      pattern: pattern, options: ignoringCase ? [.caseInsensitive] : [])
  }

  public var isValid: Bool { expression != nil }

  public func matches(in text: String) -> [PatternMatch] {
    guard let expression = expression else { return [] }
    let source = text as NSString
    return expression.matches(in: text, range: NSRange(location: 0, length: source.length))
      .map { PatternMatch($0, in: source) }
  }

  public func firstMatch(in text: String) -> PatternMatch? {
    guard let expression = expression else { return nil }
    let source = text as NSString
    return expression.firstMatch(in: text, range: NSRange(location: 0, length: source.length))
      .map { PatternMatch($0, in: source) }
  }

  public func hasMatch(_ text: String) -> Bool { firstMatch(in: text) != nil }

  public func replacingAll(in text: String, with replacement: (PatternMatch) -> String) -> String {
    let source = text as NSString
    var result = ""
    var last = 0
    for match in matches(in: text) {
      result += source.substring(with: NSRange(location: last, length: match.start - last))
      result += replacement(match)
      last = match.end
    }
    return result + source.substring(from: last)
  }

  public func replacingAll(in text: String, with replacement: String) -> String {
    replacingAll(in: text) { _ in replacement }
  }

  public func replacingFirst(in text: String, with replacement: String) -> String {
    guard let match = firstMatch(in: text) else { return text }
    let source = text as NSString
    return source.substring(to: match.start) + replacement + source.substring(from: match.end)
  }

  public func split(_ text: String) -> [String] {
    let source = text as NSString
    var parts: [String] = []
    var last = 0
    for match in matches(in: text) where match.end > match.start {
      parts.append(source.substring(with: NSRange(location: last, length: match.start - last)))
      last = match.end
    }
    parts.append(source.substring(from: last))
    return parts
  }
}
