import AppKit

public final class AppTextField: NSTextField, PaletteObserver, NSTextFieldDelegate {
  public var onChange: ((String) -> Void)?
  public var onSubmit: ((String) -> Void)?
  public var onKey: ((NSEvent) -> Bool)?
  public var placeholder: String { didSet { paletteDidChange() } }
  private var fontSize: CGFloat

  public init(placeholder: String = "", text: String = "", fontSize: CGFloat = 14) {
    self.placeholder = placeholder
    self.fontSize = fontSize
    super.init(frame: .zero)
    stringValue = text
    font = AppFont.regular(fontSize)
    isBordered = false
    isBezeled = false
    drawsBackground = false
    focusRingType = .none
    usesSingleLineMode = true
    lineBreakMode = .byTruncatingTail
    cell?.isScrollable = true
    cell?.wraps = false
    delegate = self
    translatesAutoresizingMaskIntoConstraints = false
    setAccessibilityLabel(placeholder)
    paletteDidChange()
  }

  public required init?(coder: NSCoder) { nil }

  public var text: String {
    get { stringValue }
    set { stringValue = newValue }
  }

  public override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    paletteDidChange()
  }

  public func paletteDidChange() {
    textColor = palette.text
    placeholderAttributedString = NSAttributedString(
      string: placeholder, attributes: [.foregroundColor: palette.mutedText, .font: AppFont.regular(fontSize)])
    (currentEditor() as? NSTextView)?.insertionPointColor = palette.text
  }

  public override func becomeFirstResponder() -> Bool {
    let became = super.becomeFirstResponder()
    (currentEditor() as? NSTextView)?.insertionPointColor = palette.text
    return became
  }

  public func controlTextDidChange(_ notification: Notification) { onChange?(stringValue) }

  public func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
    if selector == #selector(NSResponder.insertNewline(_:)), let submit = onSubmit {
      submit(stringValue)
      return true
    }
    if let handle = onKey, let event = NSApp.currentEvent, event.type == .keyDown { return handle(event) }
    return false
  }

  public func focus() { window?.makeFirstResponder(self) }
}

open class FieldBox: BoxView, FocusFrame {
  public let field: AppTextField
  public var hasError = false {
    didSet {
      guard hasError != oldValue else { return }
      let isWrong = hasError
      look = { BoxLook(fill: $0.background, border: isWrong ? $0.danger : $0.fieldBorder, radius: Spacing.controlRadius) }
    }
  }

  public init(_ field: AppTextField, isTall: Bool = false, leading: NSView? = nil, trailing: NSView? = nil) {
    self.field = field
    super.init { BoxLook(fill: $0.background, border: $0.fieldBorder, radius: Spacing.controlRadius) }
    let parts = [leading, field, trailing].compactMap { $0 }
    let content = row(parts, spacing: Spacing.small)
    pin(content, .symmetric(horizontal: 13))
    heightAnchor.constraint(equalToConstant: isTall ? Spacing.tallControlHeight : Spacing.controlHeight).isActive = true
  }

  public required init?(coder: NSCoder) { nil }

  open override func mouseDown(with event: NSEvent) { field.focus() }
}
