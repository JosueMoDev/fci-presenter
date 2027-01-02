import AppKit

public protocol PaletteObserver: AnyObject {
  func paletteDidChange()
}

public protocol PaletteHost: AnyObject {
  var palette: Palette { get }
  var showsKeyboardFocus: Bool { get }
}

extension NSView {
  public var palette: Palette { (window as? PaletteHost)?.palette ?? .dark }

  public var isKeyboardFocused: Bool {
    guard let window = window, (window as? PaletteHost)?.showsKeyboardFocus ?? false else { return false }
    return window.focusedControl === self
  }

  func notifyPalette() {
    (self as? PaletteObserver)?.paletteDidChange()
    needsDisplay = true
    for child in subviews { child.notifyPalette() }
  }
}

extension NSWindow {
  public var focusedControl: NSView? {
    guard let responder = firstResponder else { return nil }
    if let editor = responder as? NSTextView, editor.isFieldEditor {
      return editor.delegate as? NSView
    }
    return responder as? NSView
  }
}

open class PaletteWindow: NSWindow, PaletteHost {
  public var palette: Palette = .dark {
    didSet {
      guard palette != oldValue else { return }
      applyPalette()
    }
  }
  public private(set) var showsKeyboardFocus = false {
    didSet { if showsKeyboardFocus != oldValue { focusRing.refresh() } }
  }
  private let focusRing = FocusRingView()

  open override var contentView: NSView? {
    didSet {
      autorecalculatesKeyViewLoop = true
      attachFocusRing()
    }
  }

  public func usePalette(_ newPalette: Palette) {
    palette = newPalette
  }

  public var onPointerDown: (() -> Void)?
  public var onKeyDown: ((NSEvent) -> Bool)?

  open override func sendEvent(_ event: NSEvent) {
    switch event.type {
    case .leftMouseDown, .rightMouseDown, .otherMouseDown:
      showsKeyboardFocus = false
      onPointerDown?()
    case .keyDown:
      let isWriting = (firstResponder as? NSTextView)?.isFieldEditor == true && event.keyCode != KeyCode.tab
      if !isWriting { showsKeyboardFocus = true }
      if let handle = onKeyDown, handle(event) {
        focusRing.refresh()
        return
      }
    default:
      break
    }
    super.sendEvent(event)
    focusRing.refresh()
  }

  open override func makeFirstResponder(_ responder: NSResponder?) -> Bool {
    let changed = super.makeFirstResponder(responder)
    focusRing.refresh()
    return changed
  }

  open override func layoutIfNeeded() {
    super.layoutIfNeeded()
    focusRing.refresh()
  }

  private func applyPalette() {
    appearance = palette.appearance
    backgroundColor = palette.background
    contentView?.notifyPalette()
    for sheet in sheets { (sheet as? PaletteWindow)?.palette = palette }
  }

  private func attachFocusRing() {
    guard let content = contentView, focusRing.superview !== content else { return }
    focusRing.removeFromSuperview()
    focusRing.frame = content.bounds
    focusRing.autoresizingMask = [.width, .height]
    content.addSubview(focusRing, positioned: .above, relativeTo: nil)
  }

  func keepFocusRingOnTop() {
    guard let content = contentView, content.subviews.last !== focusRing else { return }
    content.addSubview(focusRing, positioned: .above, relativeTo: nil)
  }
}

final class FocusRingView: NSView {
  private static let width: CGFloat = 3
  private static let gap: CGFloat = 2
  private var area: NSRect?

  override var isFlipped: Bool { true }

  override func hitTest(_ point: NSPoint) -> NSView? { nil }

  func refresh() {
    let next = currentArea()
    guard next != area else { return }
    area = next
    needsDisplay = true
    (window as? PaletteWindow)?.keepFocusRingOnTop()
  }

  override func draw(_ dirtyRect: NSRect) {
    guard let target = area else { return }
    palette.focus.setStroke()
    let inset = -(FocusRingView.gap + FocusRingView.width / 2)
    let radius = Spacing.controlRadius + FocusRingView.gap
    let ring = NSBezierPath(roundedRect: target.insetBy(dx: inset, dy: inset), xRadius: radius, yRadius: radius)
    ring.lineWidth = FocusRingView.width
    ring.stroke()
  }

  private func currentArea() -> NSRect? {
    guard let window = window as? PaletteWindow, window.showsKeyboardFocus,
      let control = window.focusedControl, control !== self, !(control is DrawsOwnFocus),
      !control.isHiddenOrHasHiddenAncestor, control.window === window
    else { return nil }
    let frame = focusFrame(of: control)
    let visible = frame.visibleRect
    if visible.isEmpty { return nil }
    return convert(visible, from: frame)
  }

  private func focusFrame(of control: NSView) -> NSView {
    var current: NSView? = control
    while let view = current {
      if view is FocusFrame { return view }
      current = view.superview
      if current is PaletteRoot { break }
    }
    return control
  }
}

public protocol DrawsOwnFocus {}

public protocol FocusFrame {}

public protocol PaletteRoot {}
