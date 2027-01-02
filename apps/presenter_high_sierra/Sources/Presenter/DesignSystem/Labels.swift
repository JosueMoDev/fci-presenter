import AppKit

public final class AppLabel: NSTextField, PaletteObserver {
  public var color: (Palette) -> NSColor { didSet { paletteDidChange() } }
  private var overlineText: String?

  public init(
    _ text: String = "", font: NSFont = AppFont.body, color: @escaping (Palette) -> NSColor = { $0.text },
    lines: Int = 1
  ) {
    self.color = color
    super.init(frame: .zero)
    stringValue = text
    self.font = font
    isEditable = false
    isSelectable = false
    isBordered = false
    drawsBackground = false
    maximumNumberOfLines = lines
    lineBreakMode = lines == 1 ? .byTruncatingTail : .byWordWrapping
    cell?.truncatesLastVisibleLine = true
    cell?.wraps = lines != 1
    translatesAutoresizingMaskIntoConstraints = false
    setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    paletteDidChange()
  }

  public required init?(coder: NSCoder) { nil }

  public override var acceptsFirstResponder: Bool { false }

  public override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    paletteDidChange()
  }

  public func paletteDidChange() {
    if let text = overlineText { return setOverline(text) }
    textColor = color(palette)
  }

  public func setText(_ text: String) {
    overlineText = nil
    stringValue = text
    textColor = color(palette)
  }

  public static func overline(_ text: String, color: @escaping (Palette) -> NSColor = { $0.mutedText }) -> AppLabel {
    let label = AppLabel(font: AppFont.regular(11), color: color)
    label.setOverline(text)
    return label
  }

  public func setOverline(_ text: String) {
    overlineText = text
    attributedStringValue = NSAttributedString(
      string: text.uppercased(), attributes: [.kern: 1.4, .font: AppFont.regular(11), .foregroundColor: color(palette)])
  }
}
