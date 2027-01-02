private let listMarker = TextPattern(
  #"^(?:(?:punto\s+)?\d{1,2}\s*(?:[.)](?!\d)|[:\-–—](?=\s|$))|[•·▪◦‣●○*\-–—])\s*"#, ignoringCase: true)
private let lineBreaks = TextPattern(#"[\r\n]+"#)

public func listedTextsIn(_ written: String) -> [String] {
  lineBreaks.split(written).compactMap { line in
    let text = listMarker.replacingFirst(in: line.trimmed(), with: "")
    return text.isEmpty ? nil : text
  }
}
