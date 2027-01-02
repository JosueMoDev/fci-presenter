private let lineBreak = TextPattern(#"\r\n?"#)
private let blankLines = TextPattern(#"\n\s*\n"#)

public func projectableLines(_ text: String) -> [String] {
  blankLines.split(lineBreak.replacingAll(in: text, with: "\n")).compactMap { block in
    let trimmed = block.trimmed()
    guard !trimmed.isEmpty else { return nil }
    return trimmed.components(separatedBy: "\n").map { $0.trimmed() }.joined(separator: "\n")
  }
}

public func lineFragments(_ text: String) -> [Fragment] {
  projectableLines(text).enumerated().map { index, line in
    Fragment(id: "line-\(index + 1)", text: line)
  }
}
