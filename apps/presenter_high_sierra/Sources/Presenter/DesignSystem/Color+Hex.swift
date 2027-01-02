import AppKit

extension NSColor {
  convenience init(hex: UInt32) {
    self.init(
      srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
      blue: CGFloat(hex & 0xFF) / 255, alpha: CGFloat((hex >> 24) & 0xFF) / 255)
  }

  func blended(to other: NSColor, _ fraction: CGFloat) -> NSColor {
    blended(withFraction: fraction, of: other) ?? self
  }
}
