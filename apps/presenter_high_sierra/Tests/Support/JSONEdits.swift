import Core

extension JSON {
  func setting(_ key: String, _ value: JSON) -> JSON {
    var fields = object ?? [:]
    fields[key] = value
    return .object(fields)
  }

  func removing(_ key: String) -> JSON {
    var fields = object ?? [:]
    fields[key] = nil
    return .object(fields)
  }
}
