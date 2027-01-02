private let writtenTitle = TextPattern(
  #"^(hermano|hermana|hno|hna|hrno|hrna|hrn|pastor|pastora|pra|pr)(?:\.\s*|\s+)(?=\S)"#, ignoringCase: true)

public enum PreacherTitle: String, CaseIterable {
  case brother, sister, pastor, womanPastor

  public var label: String {
    switch self {
    case .brother: return "Hermano"
    case .sister: return "Hermana"
    case .pastor: return "Pastor"
    case .womanPastor: return "Pastora"
    }
  }

  public static func separate(_ written: String) -> (title: PreacherTitle?, name: String) {
    let tidy = written.trimmed()
    guard let match = writtenTitle.firstMatch(in: tidy) else { return (nil, written) }
    let title: PreacherTitle
    switch match[1]?.lowercased() {
    case "hermana", "hna", "hrna": title = .sister
    case "pastor", "pr": title = .pastor
    case "pastora", "pra": title = .womanPastor
    default: title = .brother
    }
    return (title, tidy.substring(match.end))
  }
}
