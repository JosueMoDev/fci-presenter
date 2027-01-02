private let numberMarker = TextPattern(#"^(?:punto\s+)?\d{1,2}\s*(?:[.)](?!\d)|[:\-–—](?=\s|$))"#, ignoringCase: true)
private let letterMarker = TextPattern(#"^(?:[a-z][.)]|o(?=\t))\s*"#, ignoringCase: true)
private let bulletMarker = TextPattern(#"^[•·▪◦‣●○*\-–—§]\s*"#)
private let indentMarker = TextPattern(#"^(?:\t| {2,}|\u00a0{2,})"#)
private let pastedBreaks = TextPattern(#"[\r\n\u2028]+"#)

public struct PastedLine: Hashable {
  public let text: String
  public let isSubpoint: Bool
}

public func pastedLinesIn(_ written: String) -> [PastedLine] {
  var lines: [PastedLine] = []
  var isUnderNumber = false
  for line in pastedBreaks.split(written) {
    let tidy = line.trimmed()
    let isNumbered = numberMarker.hasMatch(tidy)
    let isListed = letterMarker.hasMatch(tidy) || bulletMarker.hasMatch(tidy)
    let text =
      isNumbered
      ? listedTextsIn(tidy).first ?? ""
      : bulletMarker.replacingFirst(in: letterMarker.replacingFirst(in: tidy, with: ""), with: "").trimmed()
    if text.isEmpty { continue }
    isUnderNumber = isUnderNumber || isNumbered
    lines.append(
      PastedLine(
        text: text, isSubpoint: isUnderNumber && !isNumbered && (isListed || indentMarker.hasMatch(line))))
  }
  return lines
}
