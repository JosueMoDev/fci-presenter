import AppKit
import ObjectiveC

enum SheetStand {
  fileprivate static let parents = NSMapTable<NSWindow, NSWindow>.weakToWeakObjects()
  fileprivate static var handlers: [ObjectIdentifier: (NSApplication.ModalResponse) -> Void] = [:]
  private static var isInstalled = false

  static var isNeeded: Bool { NSScreen.screens.isEmpty }

  static func install() {
    guard !isInstalled else { return }
    isInstalled = true
    exchange(#selector(NSWindow.beginSheet(_:completionHandler:)), #selector(NSWindow.stand_beginSheet(_:completionHandler:)))
    exchange(#selector(NSWindow.endSheet(_:)), #selector(NSWindow.stand_endSheet(_:)))
    exchange(#selector(NSWindow.endSheet(_:returnCode:)), #selector(NSWindow.stand_endSheet(_:returnCode:)))
    exchange(#selector(getter: NSWindow.attachedSheet), #selector(getter: NSWindow.stand_attachedSheet))
    exchange(#selector(getter: NSWindow.sheetParent), #selector(getter: NSWindow.stand_sheetParent))
    exchange(#selector(getter: NSWindow.sheets), #selector(getter: NSWindow.stand_sheets))
    exchange(#selector(NSWindow.keyDown(with:)), #selector(NSWindow.stand_keyDown(with:)))
    exchange(#selector(NSWindow.constrainFrameRect(_:to:)), #selector(NSWindow.stand_constrainFrameRect(_:to:)))
  }

  private static func exchange(_ original: Selector, _ replacement: Selector) {
    guard
      let first = class_getInstanceMethod(NSWindow.self, original),
      let second = class_getInstanceMethod(NSWindow.self, replacement)
    else { return }
    method_exchangeImplementations(first, second)
  }

  fileprivate static func sheets(of parent: NSWindow) -> [NSWindow] {
    (parents.keyEnumerator().allObjects as? [NSWindow] ?? []).filter { parents.object(forKey: $0) === parent }
  }
}

extension NSWindow {
  @objc fileprivate func stand_beginSheet(_ sheet: NSWindow, completionHandler handler: ((NSApplication.ModalResponse) -> Void)?) {
    guard SheetStand.isNeeded else { return stand_beginSheet(sheet, completionHandler: handler) }
    SheetStand.parents.setObject(self, forKey: sheet)
    if let handler = handler { SheetStand.handlers[ObjectIdentifier(sheet)] = handler }
    sheet.orderFrontRegardless()
    sheet.makeKey()
  }

  @objc fileprivate func stand_endSheet(_ sheet: NSWindow) {
    guard SheetStand.isNeeded else { return stand_endSheet(sheet) }
    endSheet(sheet, returnCode: .stop)
  }

  @objc fileprivate func stand_endSheet(_ sheet: NSWindow, returnCode: NSApplication.ModalResponse) {
    guard SheetStand.isNeeded else { return stand_endSheet(sheet, returnCode: returnCode) }
    guard SheetStand.parents.object(forKey: sheet) === self else { return }
    SheetStand.parents.removeObject(forKey: sheet)
    sheet.orderOut(nil)
    SheetStand.handlers.removeValue(forKey: ObjectIdentifier(sheet))?(returnCode)
  }

  @objc fileprivate var stand_attachedSheet: NSWindow? {
    guard SheetStand.isNeeded else { return self.stand_attachedSheet }
    return SheetStand.sheets(of: self).last
  }

  @objc fileprivate var stand_sheetParent: NSWindow? {
    guard SheetStand.isNeeded else { return self.stand_sheetParent }
    return SheetStand.parents.object(forKey: self)
  }

  @objc fileprivate func stand_keyDown(with event: NSEvent) {
    let isCancel = event.keyCode == 53 || (event.charactersIgnoringModifiers == "." && event.modifierFlags.contains(.command))
    let cancel = #selector(NSResponder.cancelOperation(_:))
    guard SheetStand.isNeeded else { return stand_keyDown(with: event) }
    if event.keyCode == 48 {
      return event.modifierFlags.contains(.shift) ? selectPreviousKeyView(nil) : selectNextKeyView(nil)
    }
    guard isCancel, responds(to: cancel) else { return stand_keyDown(with: event) }
    perform(cancel, with: nil)
  }

  @objc fileprivate func stand_constrainFrameRect(_ frame: NSRect, to screen: NSScreen?) -> NSRect {
    guard SheetStand.isNeeded else { return stand_constrainFrameRect(frame, to: screen) }
    return frame
  }

  @objc fileprivate var stand_sheets: [NSWindow] {
    guard SheetStand.isNeeded else { return self.stand_sheets }
    return SheetStand.sheets(of: self)
  }
}
