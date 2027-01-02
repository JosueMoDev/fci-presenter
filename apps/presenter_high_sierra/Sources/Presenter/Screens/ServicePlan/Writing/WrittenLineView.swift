import AppKit
import Core

private let highlightOnLight = NSColor(hex: 0xFF9A_5200)

public final class WrittenLineView: NSTextView, PaletteObserver {
  public let lineId: String
  public private(set) var styled: StyledText
  private weak var writing: PointsWriting?
  private var typing: Set<TextFormat>?
  private var pendingTyping: Set<TextFormat>?
  private var isSubpoint = false
  private var isRestyling = false
  private let placeholder = AppLabel("", font: AppFont.regular(17), color: { $0.mutedText })

  init(id: String, styled: StyledText, writing: PointsWriting) {
    lineId = id
    self.styled = styled
    self.writing = writing
    let storage = NSTextStorage()
    let manager = NSLayoutManager()
    storage.addLayoutManager(manager)
    let container = NSTextContainer(size: NSSize(width: 100, height: CGFloat.greatestFiniteMagnitude))
    container.widthTracksTextView = true
    container.lineFragmentPadding = 0
    manager.addTextContainer(container)
    super.init(frame: .zero, textContainer: container)
    translatesAutoresizingMaskIntoConstraints = false
    drawsBackground = false
    isRichText = false
    allowsUndo = true
    isVerticallyResizable = false
    textContainerInset = .zero
    isAutomaticQuoteSubstitutionEnabled = false
    isAutomaticDashSubstitutionEnabled = false
    isAutomaticTextReplacementEnabled = false
    setAccessibilityIdentifier("written-line")
    placeholder.isHidden = true
    addSubview(placeholder)
    placeholder.leadingAnchor.constraint(equalTo: leadingAnchor).isActive = true
    placeholder.topAnchor.constraint(equalTo: topAnchor).isActive = true
    string = styled.text
    restyle()
  }

  override init(frame frameRect: NSRect, textContainer container: NSTextContainer?) {
    lineId = ""
    styled = .empty
    super.init(frame: frameRect, textContainer: container)
  }

  public required init?(coder: NSCoder) { nil }

  public var formats: Set<TextFormat> {
    let range = selectedRange()
    return typing ?? styled.formatsIn(range.location, range.location + range.length)
  }

  public func place(isSubpoint: Bool, number: Int, hint: String?) {
    self.isSubpoint = isSubpoint
    placeholder.setText(hint ?? "")
    placeholder.font = isSubpoint ? AppFont.regular(15) : AppFont.regular(17)
    setAccessibilityLabel(isSubpoint ? "Subpunto del punto \(number)" : "Punto \(number)")
    refreshPlaceholder()
    restyle()
  }

  public func show(_ next: StyledText) {
    styled = next
    typing = nil
    isRestyling = true
    string = next.text
    isRestyling = false
    restyle()
    setSelectedRange(NSRange(location: next.text.length, length: 0))
  }

  public func toggle(_ format: TextFormat) {
    let range = selectedRange()
    if range.length == 0 {
      let current = formats
      typing = current.contains(format) ? current.subtracting([format]) : current.union([format])
    } else {
      styled = styled.toggled(format, range.location, range.location + range.length)
      restyle()
    }
    writing?.follow(lineId)
  }

  public func paletteDidChange() { restyle() }

  public override var intrinsicContentSize: NSSize {
    guard let manager = layoutManager, let container = textContainer else { return super.intrinsicContentSize }
    manager.ensureLayout(for: container)
    let height = max(manager.usedRect(for: container).height, lineHeight)
    return NSSize(width: NSView.noIntrinsicMetric, height: ceil(height))
  }

  public override func setFrameSize(_ newSize: NSSize) {
    let widthChanged = abs(newSize.width - frame.width) > 0.5
    super.setFrameSize(newSize)
    if widthChanged { invalidateIntrinsicContentSize() }
  }

  public override func becomeFirstResponder() -> Bool {
    let became = super.becomeFirstResponder()
    if became { DispatchQueue.main.async { [weak self] in self.map { $0.writing?.follow($0.lineId) } } }
    return became
  }

  public override func shouldChangeText(in range: NSRange, replacementString: String?) -> Bool {
    if let written = replacementString, !isRestyling, written.contains("\n") || written.contains("\r") {
      let id = lineId
      DispatchQueue.main.async { [weak writing] in
        if written.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { writing?.breakLine() } else { writing?.paste(id, range, written) }
      }
      return false
    }
    pendingTyping = formats
    return super.shouldChangeText(in: range, replacementString: replacementString)
  }

  public override func didChangeText() {
    super.didChangeText()
    guard !isRestyling else { return }
    let range = selectedRange()
    styled = styled.edited(string, caret: range.length == 0 ? range.location : nil, typing: pendingTyping)
    pendingTyping = nil
    typing = nil
    if !hasMarkedText() { restyle() }
    refreshPlaceholder()
    invalidateIntrinsicContentSize()
    writing?.follow(lineId)
  }

  public override func setSelectedRanges(_ ranges: [NSValue], affinity: NSSelectionAffinity, stillSelecting: Bool) {
    let before = selectedRanges
    super.setSelectedRanges(ranges, affinity: affinity, stillSelecting: stillSelecting)
    guard ranges != before, !isRestyling else { return }
    typing = nil
    writing?.follow(lineId)
  }

  public override func keyDown(with event: NSEvent) {
    guard !hasMarkedText(), let writing = writing, let action = actionFor(event, writing) else {
      super.keyDown(with: event)
      return
    }
    action()
  }

  private func actionFor(_ event: NSEvent, _ writing: PointsWriting) -> (() -> Void)? {
    let flags = event.modifierFlags.intersection([.command, .control, .option, .shift])
    if flags.contains(.command) || flags.contains(.control) {
      switch event.charactersIgnoringModifiers?.lowercased() {
      case "b": return { writing.toggle(.bold) }
      case "i": return { writing.toggle(.italic) }
      default: return nil
      }
    }
    if flags.contains(.option) { return nil }
    let isShifted = flags.contains(.shift)
    let selection = selectedRange()
    let isAtStart = selection.length == 0 && selection.location == 0
    let isAtEnd = selection.length == 0 && selection.location == string.length
    let index = writing.indexOf(lineId)
    switch event.keyCode {
    case KeyCode.tab: return { writing.level(isSubpoint: !isShifted) }
    case KeyCode.escape: return { writing.leave() }
    case KeyCode.enter, KeyCode.numpadEnter: return { writing.breakLine() }
    case KeyCode.delete where isAtStart && index > 0: return { writing.joinWithPrevious() }
    case KeyCode.forwardDelete where isAtEnd: return { writing.joinWithNext() }
    default: break
    }
    if isShifted { return nil }
    switch event.keyCode {
    case KeyCode.up where isOnEdge(-1, writing): return { writing.goToLine(-1, atStart: false) }
    case KeyCode.down where isOnEdge(1, writing): return { writing.goToLine(1, atStart: false) }
    case KeyCode.left where isAtStart: return { writing.goToLine(-1, atStart: false) }
    case KeyCode.right where isAtEnd: return { writing.goToLine(1, atStart: true) }
    default: return nil
    }
  }

  private func isOnEdge(_ step: Int, _ writing: PointsWriting) -> Bool {
    let target = writing.indexOf(lineId) + step
    guard target >= 0, target < writing.lines.count, let manager = layoutManager, let container = textContainer else { return false }
    let caret = selectedRange().location + (step > 0 ? selectedRange().length : 0)
    let glyphCount = manager.numberOfGlyphs
    guard glyphCount > 0 else { return true }
    let glyph = min(manager.glyphIndexForCharacter(at: caret), glyphCount - 1)
    var line = manager.lineFragmentRect(forGlyphAt: glyph, effectiveRange: nil)
    if caret == string.length, manager.extraLineFragmentTextContainer === container { line = manager.extraLineFragmentRect }
    let used = manager.usedRect(for: container)
    return step < 0 ? line.minY <= used.minY + 0.5 : line.maxY >= used.maxY - 0.5
  }

  private var lineHeight: CGFloat { 22 }

  private var look: TextLook {
    let size: CGFloat = isSubpoint ? 15 : 17
    let font = isSubpoint ? AppFont.regular(size) : AppFont.medium(size)
    return TextLook(font: font, color: isSubpoint ? palette.text.withAlphaComponent(0.8) : palette.text, lineHeight: lineHeight)
  }

  private func restyle() {
    guard let storage = textStorage else { return }
    let selection = selectedRanges
    let current = look
    let shown = styledString(styled, current, highlight: palette.isDark ? OutputStyle.warmLine : highlightOnLight)
    guard shown.string == storage.string else { return }
    isRestyling = true
    storage.beginEditing()
    shown.enumerateAttributes(in: NSRange(location: 0, length: shown.length)) { attributes, range, _ in
      storage.setAttributes(attributes, range: range)
    }
    storage.endEditing()
    typingAttributes = current.attributes
    insertionPointColor = palette.text
    selectedRanges = selection
    isRestyling = false
    invalidateIntrinsicContentSize()
  }

  private func refreshPlaceholder() { placeholder.isHidden = !string.isEmpty || placeholder.stringValue.isEmpty }
}
