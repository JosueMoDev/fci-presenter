import Foundation

public func newId() -> String {
  UUID().uuidString.lowercased()
}
