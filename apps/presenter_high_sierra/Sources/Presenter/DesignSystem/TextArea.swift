import AppKit

public final class TextAreaView: NSTextView, PaletteObserver {
  public var placeholder = "" { didSet { needsDisplay = true } }
  public var onKey: ((NSEvent) -> Bool)?

  public func paletteDidChange() {
    textColor = palette.text
    insertionPointColor = palette.text
    typingAttributes[.foregroundColor] = palette.text
    needsDisplay = true
  }

  public override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    paletteDidChange()
  }

  public override func keyDown(with event: NSEvent) {
    if let handle = onKey, handle(event) { return }
    super.keyDown(with: event)
  }

  public override func draw(_ dirtyRect: NSRect) {
    super.draw(dirtyRect)
    guard string.isEmpty, !placeholder.isEmpty else { return }
    let origin = NSPoint(x: textContainerInset.width + (textContainer?.lineFragmentPadding ?? 0), y: textContainerInset.height)
    NSAttributedString(string: placeholder, attributes: [.font: font ?? AppFont.body, .foregroundColor: palette.mutedText])
      .draw(at: origin)
  }

  public override func didChangeText() {
    super.didChangeText()
    needsDisplay = true
  }
}

public final class TextArea: BoxView, FocusFrame, NSTextViewDelegate {
  public static let lineHeight: CGFloat = 20
  private static let padding: CGFloat = 12

  public let textView = TextAreaView()
  public var onChange: ((String) -> Void)?
  private let scroll = NSScrollView()
  private let minLines: Int
  private let maxLines: Int
  private var height: NSLayoutConstraint?
  private let fill: (Palette) -> NSColor
  public var hasErrorBorder = false {
    didSet {
      guard hasErrorBorder != oldValue else { return }
      let isWrong = hasErrorBorder
      let fill = self.fill
      look = { BoxLook(fill: fill($0), border: isWrong ? $0.danger : $0.fieldBorder, radius: Spacing.controlRadius) }
    }
  }

  public init(
    placeholder: String = "", text: String = "", minLines: Int, maxLines: Int, expands: Bool = false,
    fill: @escaping (Palette) -> NSColor = { $0.raised }
  ) {
    self.minLines = minLines
    self.maxLines = expands ? minLines : maxLines
    self.fill = fill
    super.init { BoxLook(fill: fill($0), border: $0.fieldBorder, radius: Spacing.controlRadius) }
    translatesAutoresizingMaskIntoConstraints = false
    let style = NSMutableParagraphStyle()
    style.minimumLineHeight = TextArea.lineHeight
    style.maximumLineHeight = TextArea.lineHeight
    textView.defaultParagraphStyle = style
    textView.font = AppFont.body
    textView.typingAttributes = [.font: AppFont.body, .paragraphStyle: style]
    textView.string = text
    textView.placeholder = placeholder
    textView.isRichText = false
    textView.allowsUndo = true
    textView.drawsBackground = false
    textView.isVerticallyResizable = true
    textView.isHorizontallyResizable = false
    textView.autoresizingMask = [.width]
    textView.textContainer?.widthTracksTextView = true
    textView.textContainerInset = NSSize(width: 8, height: 0)
    textView.isAutomaticQuoteSubstitutionEnabled = false
    textView.isAutomaticDashSubstitutionEnabled = false
    textView.delegate = self
    textView.setAccessibilityLabel(placeholder)
    scroll.translatesAutoresizingMaskIntoConstraints = false
    scroll.drawsBackground = false
    scroll.hasVerticalScroller = maxLines > 1 || expands
    scroll.autohidesScrollers = true
    scroll.documentView = textView
    _ = pin(scroll, Insets(top: TextArea.padding, left: 5, bottom: TextArea.padding, right: 5))
    if expands {
      heightAnchor.constraint(greaterThanOrEqualToConstant: heightFor(lines: minLines)).isActive = true
    } else {
      let constraint = heightAnchor.constraint(equalToConstant: heightFor(lines: minLines))
      constraint.isActive = true
      height = constraint
    }
  }

  public required init?(coder: NSCoder) { nil }

  public var text: String {
    get { textView.string }
    set {
      guard newValue != textView.string else { return }
      textView.string = newValue
      fit()
    }
  }

  public func focus() { window?.makeFirstResponder(textView) }

  public override func mouseDown(with event: NSEvent) { focus() }

  public func textDidChange(_ notification: Notification) {
    fit()
    onChange?(textView.string)
  }

  public override func layout() {
    super.layout()
    fit()
  }

  private func heightFor(lines: Int) -> CGFloat { CGFloat(lines) * TextArea.lineHeight + TextArea.padding * 2 }

  private func fit() {
    guard minLines != maxLines, let manager = textView.layoutManager, let container = textView.textContainer else { return }
    manager.ensureLayout(for: container)
    let used = manager.usedRect(for: container).height
    let lines = min(max(Int((used / TextArea.lineHeight).rounded(.up)), minLines), maxLines)
    let next = heightFor(lines: lines)
    if height?.constant != next { height?.constant = next }
  }
}
