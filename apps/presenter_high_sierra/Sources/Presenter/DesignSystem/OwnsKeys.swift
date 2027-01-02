import AppKit

public protocol OwnsKeys: AnyObject {
  func ownsKey(_ event: NSEvent) -> Bool
}

private let sliderKeys: Set<UInt16> = [KeyCode.left, KeyCode.right, KeyCode.up, KeyCode.down, KeyCode.home, KeyCode.end]

extension SteppedSlider: OwnsKeys {
  public func ownsKey(_ event: NSEvent) -> Bool { sliderKeys.contains(event.keyCode) }
}

extension ClockRuler: OwnsKeys {
  public func ownsKey(_ event: NSEvent) -> Bool { isEnabled && KeyboardState.hasNoModifier(event) && sliderKeys.contains(event.keyCode) }
}

extension NumberWheel: OwnsKeys {
  public func ownsKey(_ event: NSEvent) -> Bool {
    guard KeyboardState.hasNoModifier(event) else { return false }
    if let typed = event.characters, Int(typed) != nil { return true }
    return [KeyCode.left, KeyCode.right, KeyCode.up, KeyCode.down].contains(event.keyCode)
  }
}
