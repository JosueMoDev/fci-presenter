import Foundation

private let accentedLetters: [Unicode.Scalar: Unicode.Scalar] = {
  let plainLetters: [(Unicode.Scalar, String)] = [
    ("a", "áàâäãå"), ("e", "éèêë"), ("i", "íìîï"), ("o", "óòôöõ"), ("u", "úùûü"), ("n", "ñ"),
    ("c", "ç"),
  ]
  var table: [Unicode.Scalar: Unicode.Scalar] = [:]
  for (plain, accented) in plainLetters {
    for letter in accented.unicodeScalars { table[letter] = plain }
  }
  return table
}()

private let writtenWordPattern = TextPattern(#"[\p{L}\p{N}\p{M}]+"#)

private func isMark(_ scalar: Unicode.Scalar) -> Bool {
  switch scalar.properties.generalCategory {
  case .nonspacingMark, .spacingMark, .enclosingMark: return true
  default: return false
  }
}

private func isLetterOrNumber(_ scalar: Unicode.Scalar) -> Bool {
  switch scalar.properties.generalCategory {
  case .uppercaseLetter, .lowercaseLetter, .titlecaseLetter, .modifierLetter, .otherLetter,
    .decimalNumber, .letterNumber, .otherNumber:
    return true
  default:
    return false
  }
}

public func searchWords(_ text: String) -> [String] {
  var words: [String] = []
  var current = String.UnicodeScalarView()
  for scalar in text.lowercased().unicodeScalars where !isMark(scalar) {
    let plain = accentedLetters[scalar] ?? scalar
    if isLetterOrNumber(plain) {
      current.append(plain)
    } else if !current.isEmpty {
      words.append(String(current))
      current = String.UnicodeScalarView()
    }
  }
  if !current.isEmpty { words.append(String(current)) }
  return words
}

public func matchesWords(_ text: String, _ words: [String]) -> Bool {
  let textWords = searchWords(text)
  return words.allSatisfy { word in textWords.contains { $0.starts(withLiteral: word) } }
}

public func matchingLineIndex(_ lines: [String], _ words: [String]) -> Int? {
  for (index, line) in lines.enumerated() where matchesWords(line, words) {
    return index
  }
  var index = 0
  while index + 1 < lines.count {
    if matchesWords("\(lines[index]) \(lines[index + 1])", words) { return index }
    index += 1
  }
  return nil
}

public func writtenWords(_ text: String) -> [String] {
  writtenWordPattern.matches(in: text).compactMap { match in
    guard let word = match[0], !searchWords(word).isEmpty else { return nil }
    return word
  }
}
