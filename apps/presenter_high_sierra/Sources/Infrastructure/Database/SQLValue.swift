public enum SQLValue: Equatable {
  case null
  case int(Int64)
  case double(Double)
  case text(String)

  init(_ value: String?) { self = value.map { .text($0) } ?? .null }
  init(_ value: Int?) { self = value.map { .int(Int64($0)) } ?? .null }
  init(_ value: Bool) { self = .int(value ? 1 : 0) }

  var text: String? {
    guard case .text(let value) = self else { return nil }
    return value
  }

  var int: Int? {
    switch self {
    case .int(let value): return Int(value)
    case .double(let value): return Int(value)
    default: return nil
    }
  }

  var bool: Bool { int == 1 }
}

public struct SQLRow {
  private let values: [String: SQLValue]

  init(_ values: [String: SQLValue]) {
    self.values = values
  }

  subscript(column: String) -> SQLValue { values[column] ?? .null }

  func text(_ column: String) -> String { self[column].text ?? "" }
}

public struct SQLError: Error, CustomStringConvertible {
  public let description: String

  init(_ description: String) {
    self.description = description
  }
}
