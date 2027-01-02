import AppKit

public struct KeyAction {
  public let run: (() -> Void)?
  public let repeats: Bool

  public init(_ run: (() -> Void)?, repeats: Bool = false) {
    self.run = run
    self.repeats = repeats
  }

  public static let swallowed = KeyAction(nil)

  public func perform(_ event: NSEvent) {
    if !event.isARepeat || repeats { run?() }
  }
}
