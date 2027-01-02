import AppKit

public enum OutputBackgroundStyle: String, CaseIterable {
  case purple, night, sunset

  public var label: String {
    switch self {
    case .purple: return "Morado"
    case .night: return "Noche"
    case .sunset: return "Atardecer"
    }
  }

  public var colors: [NSColor] {
    switch self {
    case .purple: return [NSColor(hex: 0xFF14_213D), NSColor(hex: 0xFF5B_2A86)]
    case .night: return [NSColor(hex: 0xFF05_0B18), NSColor(hex: 0xFF12_405A)]
    case .sunset: return [NSColor(hex: 0xFF2B_1240), NSColor(hex: 0xFFA8_502F)]
    }
  }

  public func apply(to gradient: CAGradientLayer) {
    gradient.colors = colors.map { $0.cgColor }
    gradient.startPoint = CGPoint(x: 0, y: 0)
    gradient.endPoint = CGPoint(x: 1, y: 1)
  }
}
