public func distinctNames<Names: Sequence>(_ names: Names) -> [String] where Names.Element == String {
  var keys: Set<String> = []
  var kept: [String] = []
  for name in names.map({ $0.trimmed() }) where !name.isEmpty {
    let key = searchWords(name).joined(separator: " ")
    if keys.insert(key).inserted { kept.append(name) }
  }
  return kept
}
