import Foundation

public enum JSON: Equatable {
  case null
  case bool(Bool)
  case int(Int)
  case double(Double)
  case string(String)
  case array([JSON])
  case object([String: JSON])

  public subscript(key: String) -> JSON? {
    guard case .object(let values) = self else { return nil }
    return values[key]
  }

  public var string: String? {
    guard case .string(let value) = self else { return nil }
    return value
  }

  public var int: Int? {
    guard case .int(let value) = self else { return nil }
    return value
  }

  public var number: Double? {
    switch self {
    case .int(let value): return Double(value)
    case .double(let value): return value
    default: return nil
    }
  }

  public var bool: Bool? {
    guard case .bool(let value) = self else { return nil }
    return value
  }

  public var array: [JSON]? {
    guard case .array(let values) = self else { return nil }
    return values
  }

  public var object: [String: JSON]? {
    guard case .object(let values) = self else { return nil }
    return values
  }

  public var isNull: Bool { self == .null }

  public var strings: [String] { array?.compactMap { $0.string } ?? [] }
}

extension JSON {
  public static func parse(_ data: Data) -> JSON? {
    guard let value = try? JSONSerialization.jsonObject(with: data, options: [.allowFragments])
    else { return nil }
    return JSON(foundation: value)
  }

  public static func parse(text: String) -> JSON? { parse(Data(text.utf8)) }

  public var data: Data {
    (try? JSONSerialization.data(withJSONObject: foundation, options: [.sortedKeys, .fragmentsAllowed]))
      ?? Data("null".utf8)
  }

  public var text: String { String(decoding: data, as: UTF8.self) }

  private init?(foundation value: Any) {
    switch value {
    case is NSNull:
      self = .null
    case let number as NSNumber:
      if CFGetTypeID(number) == CFBooleanGetTypeID() {
        self = .bool(number.boolValue)
      } else if CFNumberIsFloatType(number) {
        self = .double(number.doubleValue)
      } else {
        self = .int(number.intValue)
      }
    case let text as String:
      self = .string(text)
    case let values as [Any]:
      var converted: [JSON] = []
      for item in values {
        guard let json = JSON(foundation: item) else { return nil }
        converted.append(json)
      }
      self = .array(converted)
    case let values as [String: Any]:
      var converted: [String: JSON] = [:]
      for (key, item) in values {
        guard let json = JSON(foundation: item) else { return nil }
        converted[key] = json
      }
      self = .object(converted)
    default:
      return nil
    }
  }

  private var foundation: Any {
    switch self {
    case .null: return NSNull()
    case .bool(let value): return NSNumber(value: value)
    case .int(let value): return NSNumber(value: value)
    case .double(let value): return NSNumber(value: value)
    case .string(let value): return value
    case .array(let values): return values.map { $0.foundation }
    case .object(let values): return values.mapValues { $0.foundation }
    }
  }
}

extension JSON: ExpressibleByNilLiteral, ExpressibleByBooleanLiteral, ExpressibleByIntegerLiteral,
  ExpressibleByFloatLiteral, ExpressibleByStringLiteral, ExpressibleByArrayLiteral,
  ExpressibleByDictionaryLiteral
{
  public init(nilLiteral: ()) { self = .null }
  public init(booleanLiteral value: Bool) { self = .bool(value) }
  public init(integerLiteral value: Int) { self = .int(value) }
  public init(floatLiteral value: Double) { self = .double(value) }
  public init(stringLiteral value: String) { self = .string(value) }
  public init(arrayLiteral elements: JSON...) { self = .array(elements) }
  public init(dictionaryLiteral elements: (String, JSON)...) {
    var values: [String: JSON] = [:]
    for (key, value) in elements { values[key] = value }
    self = .object(values)
  }
}

extension JSON {
  public init(_ value: String?) { self = value.map { .string($0) } ?? .null }
  public init(_ value: Int?) { self = value.map { .int($0) } ?? .null }
  public init(strings: [String]) { self = .array(strings.map { .string($0) }) }
}
