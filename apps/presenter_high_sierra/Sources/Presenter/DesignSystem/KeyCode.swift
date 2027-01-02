import AppKit

public enum KeyCode {
  public static let tab: UInt16 = 48
  public static let enter: UInt16 = 36
  public static let numpadEnter: UInt16 = 76
  public static let space: UInt16 = 49
  public static let escape: UInt16 = 53
  public static let delete: UInt16 = 51
  public static let forwardDelete: UInt16 = 117
  public static let left: UInt16 = 123
  public static let right: UInt16 = 124
  public static let down: UInt16 = 125
  public static let up: UInt16 = 126
  public static let pageUp: UInt16 = 116
  public static let pageDown: UInt16 = 121
  public static let home: UInt16 = 115
  public static let end: UInt16 = 119
}

public enum KeyboardState {
  private static let relevant: NSEvent.ModifierFlags = [.command, .control, .option, .shift]

  private static func flags(_ event: NSEvent?) -> NSEvent.ModifierFlags {
    (event?.modifierFlags ?? NSEvent.modifierFlags).intersection(relevant)
  }

  private static func hasCommand(_ flags: NSEvent.ModifierFlags) -> Bool {
    flags.contains(.command) || flags.contains(.control)
  }

  public static func hasOnlyCommand(_ event: NSEvent? = nil) -> Bool {
    let current = flags(event)
    return hasCommand(current) && !current.contains(.option) && !current.contains(.shift)
  }

  public static func hasOnlyOption(_ event: NSEvent? = nil) -> Bool {
    let current = flags(event)
    return current.contains(.option) && !hasCommand(current) && !current.contains(.shift)
  }

  public static func hasOnlyShift(_ event: NSEvent? = nil) -> Bool {
    let current = flags(event)
    return current.contains(.shift) && !hasCommand(current) && !current.contains(.option)
  }

  public static func hasNoModifier(_ event: NSEvent? = nil) -> Bool { flags(event).isEmpty }

  public static func focusedField(in window: NSWindow?) -> NSTextView? {
    guard let editor = window?.firstResponder as? NSTextView, editor.isEditable else { return nil }
    return editor
  }

  public static func isEditingText(in window: NSWindow?) -> Bool {
    !(focusedField(in: window)?.string.isEmpty ?? true)
  }

  public static func isButtonFocused(in window: NSWindow?) -> Bool {
    focusedField(in: window) == nil && window?.firstResponder is NSButton
  }
}
