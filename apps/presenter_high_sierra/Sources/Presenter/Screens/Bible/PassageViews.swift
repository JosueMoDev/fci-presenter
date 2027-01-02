import AppKit
import Core

public final class PassageMatchTile: NSView, PaletteObserver {
  private let citation = AppLabel("", font: AppFont.regular(14), color: { $0.accent })
  private let text = AppLabel("", font: AppFont.regular(14), lines: 3)
  private var isMarked = false
  private var onOpen: (() -> Void)?

  public init() {
    super.init(frame: .zero)
    _ = pin(column([citation, text], spacing: 0), Insets.all(Spacing.small))
    setAccessibilityElement(true)
    setAccessibilityRole(.button)
  }

  public required init?(coder: NSCoder) { nil }

  public func show(_ match: VerseMatch, isMarked marked: Bool, onOpen open: @escaping () -> Void) {
    citation.setText(match.citation)
    text.setText(match.verse.text)
    isMarked = marked
    onOpen = open
    setAccessibilityLabel("\(match.citation), \(match.verse.text)")
    setAccessibilitySelected(marked)
    setAccessibilityIdentifier("passage-match-\(match.citation)")
    needsDisplay = true
  }

  public func paletteDidChange() { needsDisplay = true }

  public override func draw(_ dirtyRect: NSRect) {
    guard isMarked else { return }
    let frame = NSBezierPath(roundedRect: bounds.insetBy(dx: 1, dy: 1), xRadius: Spacing.controlRadius, yRadius: Spacing.controlRadius)
    frame.lineWidth = 2
    palette.text.setStroke()
    frame.stroke()
  }

  public override func mouseDown(with event: NSEvent) {}

  public override func mouseUp(with event: NSEvent) {
    if bounds.contains(convert(event.locationInWindow, from: nil)) { onOpen?() }
  }

  public override func accessibilityPerformPress() -> Bool {
    onOpen?()
    return true
  }
}

public final class PassageMatchesView: NSScrollView, NSTableViewDataSource, NSTableViewDelegate {
  private static let rowHeight: CGFloat = 100

  private let table = NSTableView()
  private var matches: [VerseMatch] = []
  private var marked: Int?
  private let onOpen: (Int) -> Void

  public init(onOpen: @escaping (Int) -> Void) {
    self.onOpen = onOpen
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    drawsBackground = false
    hasVerticalScroller = true
    autohidesScrollers = true
    table.addTableColumn(NSTableColumn(identifier: NSUserInterfaceItemIdentifier("match")))
    table.headerView = nil
    table.backgroundColor = .clear
    table.intercellSpacing = .zero
    table.rowHeight = PassageMatchesView.rowHeight
    table.selectionHighlightStyle = .none
    table.columnAutoresizingStyle = .uniformColumnAutoresizingStyle
    table.refusesFirstResponder = true
    table.dataSource = self
    table.delegate = self
    documentView = table
    contentInsets = NSEdgeInsets(top: 0, left: 0, bottom: Spacing.large, right: 0)
  }

  public required init?(coder: NSCoder) { nil }

  public func show(_ next: [VerseMatch], marked nextMarked: Int?) {
    let isNewSearch = next != matches
    let markChanged = nextMarked != marked
    matches = next
    marked = nextMarked
    table.reloadData()
    if isNewSearch { contentView.scroll(to: .zero) }
    if isNewSearch || markChanged, let marked = nextMarked {
      DispatchQueue.main.async { [weak self] in
        guard let self = self else { return }
        let height = PassageMatchesView.rowHeight
        revealRange(self, top: CGFloat(marked) * height, bottom: CGFloat(marked + 1) * height)
      }
    }
  }

  public func numberOfRows(in tableView: NSTableView) -> Int { matches.count }

  public func tableView(_ tableView: NSTableView, shouldSelectRow row: Int) -> Bool { false }

  public func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
    let tile =
      (tableView.makeView(withIdentifier: NSUserInterfaceItemIdentifier("match"), owner: nil) as? PassageMatchTile)
      ?? PassageMatchTile()
    tile.identifier = NSUserInterfaceItemIdentifier("match")
    tile.show(matches[row], isMarked: row == marked) { [weak self] in self?.onOpen(row) }
    return tile
  }
}

public final class PassageVerseView: NSView, PaletteObserver {
  public let verse: Int
  private let label = NSTextField(labelWithString: "")
  public let part: VerseText
  public var isCovered = false {
    didSet {
      guard isCovered != oldValue else { return }
      setAccessibilitySelected(isCovered)
      needsDisplay = true
    }
  }
  public var isMarked = false { didSet { if isMarked != oldValue { needsDisplay = true } } }
  public var hasFocus = false { didSet { if hasFocus != oldValue { needsDisplay = true } } }

  public init(part: VerseText) {
    self.part = part
    verse = part.verse
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    label.translatesAutoresizingMaskIntoConstraints = false
    label.maximumNumberOfLines = 0
    label.lineBreakMode = .byWordWrapping
    label.cell?.wraps = true
    label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    addSubview(label)
    NSLayoutConstraint.activate([
      label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Spacing.small),
      label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Spacing.small),
      label.topAnchor.constraint(equalTo: topAnchor, constant: 4),
      label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),
    ])
    setAccessibilityElement(true)
    setAccessibilityRole(.button)
    setAccessibilityLabel("\(part.label) \(part.text)")
    setAccessibilityIdentifier("passage-verse-\(part.verse)")
    paletteDidChange()
  }

  public required init?(coder: NSCoder) { nil }

  public override func layout() {
    super.layout()
    let width = bounds.width - Spacing.small * 2
    if width > 0, label.preferredMaxLayoutWidth != width { label.preferredMaxLayoutWidth = width }
  }

  public override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    paletteDidChange()
  }

  public func paletteDidChange() {
    let text = NSMutableAttributedString(
      string: "\(part.label)  ", attributes: [.font: AppFont.semibold(13), .foregroundColor: palette.accent])
    let style = NSMutableParagraphStyle()
    let height: CGFloat = 18 * 1.6
    style.minimumLineHeight = height
    style.maximumLineHeight = height
    text.append(
      NSAttributedString(
        string: part.text, attributes: [.font: ReadingStyle.font(18), .foregroundColor: palette.text]))
    text.addAttribute(.paragraphStyle, value: style, range: NSRange(location: 0, length: text.length))
    label.attributedStringValue = text
    needsDisplay = true
  }

  public override func draw(_ dirtyRect: NSRect) {
    let shape = NSBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), xRadius: Spacing.controlRadius, yRadius: Spacing.controlRadius)
    if isCovered {
      palette.accentSurface.setFill()
      shape.fill()
    }
    if isMarked && hasFocus {
      palette.accent.setStroke()
      shape.lineWidth = 1
      shape.stroke()
    }
  }
}

public final class PassageTextView: NSScrollView {
  private static let minDragDistance: CGFloat = 8

  public var onChange: ((PassageSelection) -> Void)?
  public var onConfirm: (() -> Void)?
  private let document = PassageDocument()
  private var selection: PassageSelection?
  private var verses: [Int: PassageVerseView] = [:]
  private let waitForSecondClick = Later()
  private var clicked: Int?
  private var beforeClick: PassageSelection?
  private var beforeDrag: PassageSelection?
  private var pressedAt = NSPoint.zero
  private var isAdding = false
  private var dragStart: Int?
  private var dragEnd: Int?

  public init() {
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    drawsBackground = false
    hasVerticalScroller = true
    autohidesScrollers = true
    documentView = document
    document.owner = self
    document.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      document.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
      document.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
      document.topAnchor.constraint(equalTo: contentView.topAnchor),
    ])
  }

  public required init?(coder: NSCoder) { nil }

  public var focusTarget: NSView { document }

  public func show(_ next: PassageSelection) {
    let before = selection
    selection = next
    if before?.chapter != next.chapter { build(next.chapter) }
    let hasFocus = window?.firstResponder === document
    for view in document.verseViews {
      view.isCovered = next.covers(view.part)
      view.isMarked = view.verse == next.markedVerse
      view.hasFocus = hasFocus
    }
    if before?.markedVerse != next.markedVerse || before?.chapter != next.chapter {
      DispatchQueue.main.async { [weak self] in self?.showMarked() }
    }
  }

  fileprivate func focusChanged() {
    guard let selection = selection else { return }
    show(selection)
  }

  private func build(_ chapter: BibleChapter) {
    document.subviews.forEach { $0.removeFromSuperview() }
    verses = [:]
    var shown: Set<Int> = []
    var views: [NSView] = []
    for block in chapter.blocks {
      if !block.heading.isEmpty {
        let heading = AppLabel(block.heading, font: ReadingStyle.font(ReadingStyle.headingSize, bold: true), lines: 0)
        let holder = FlippedView()
        holder.translatesAutoresizingMaskIntoConstraints = false
        _ = holder.pin(heading, Insets.all(Spacing.small))
        views.append(holder)
      }
      for part in block.verses {
        let view = PassageVerseView(part: part)
        if shown.insert(part.verse).inserted { verses[part.verse] = view }
        views.append(view)
      }
    }
    _ = document.pin(stretchedColumn(views))
  }

  private func showMarked() {
    guard dragStart == nil, let marked = selection?.markedVerse, let view = verses[marked] else { return }
    let rect = view.convert(view.bounds, to: document)
    revealRange(self, top: rect.minY, bottom: rect.maxY)
  }

  private func verseAt(_ point: NSPoint) -> Int? {
    var closest: Int?
    for (verse, view) in verses.sorted(by: { $0.key < $1.key }) {
      let frame = view.convert(view.bounds, to: document)
      if point.y >= frame.minY { closest = verse }
    }
    return closest
  }

  fileprivate func press(_ event: NSEvent) {
    let point = document.convert(event.locationInWindow, from: nil)
    dragEnd = nil
    dragStart = verseAt(point)
    pressedAt = point
    beforeDrag = selection
    isAdding = KeyboardState.hasOnlyCommand(event)
  }

  fileprivate func drag(_ event: NSEvent) {
    guard dragStart != nil else { return }
    let point = document.convert(event.locationInWindow, from: nil)
    let distance = hypot(point.x - pressedAt.x, point.y - pressedAt.y)
    if distance >= PassageTextView.minDragDistance || dragEnd != nil { spanTo(point) }
    if dragEnd != nil {
      _ = document.autoscroll(with: event)
      spanTo(document.convert(event.locationInWindow, from: nil))
    }
  }

  fileprivate func release(_ event: NSEvent) {
    let wasDrag = dragEnd != nil
    let point = document.convert(event.locationInWindow, from: nil)
    dragStart = nil
    guard !wasDrag else { return }
    let hit = document.verseViews.first { $0.convert($0.bounds, to: document).contains(point) }
    if let verse = hit?.verse { click(verse, event) }
  }

  private func spanTo(_ point: NSPoint) {
    guard let start = dragStart, let end = verseAt(point), end != (dragEnd ?? start), let before = beforeDrag else { return }
    dragEnd = end
    onChange?(before.spanning(start, end, isAdding: isAdding))
  }

  private func click(_ verse: Int, _ event: NSEvent) {
    guard dragEnd == nil, let selection = selection else { return }
    let isSecond = clicked == verse && waitForSecondClick.isWaiting
    waitForSecondClick.cancel()
    if isSecond {
      if let before = beforeClick, before.includes(verse) { onChange?(before) }
      onConfirm?()
      return
    }
    clicked = verse
    beforeClick = selection
    waitForSecondClick.run(after: VerseClicks.wait) { [weak self] in self?.clicked = nil }
    onChange?(KeyboardState.hasOnlyCommand(event) ? selection.toggling(verse) : selection.choosing(verse))
  }
}

final class PassageDocument: FlippedView {
  weak var owner: PassageTextView?

  var verseViews: [PassageVerseView] {
    subviews.flatMap { $0.subviews }.compactMap { $0 as? PassageVerseView }
  }

  override var acceptsFirstResponder: Bool { true }

  override func becomeFirstResponder() -> Bool {
    DispatchQueue.main.async { [weak self] in self?.owner?.focusChanged() }
    return true
  }

  override func resignFirstResponder() -> Bool {
    DispatchQueue.main.async { [weak self] in self?.owner?.focusChanged() }
    return true
  }

  override func mouseDown(with event: NSEvent) {
    window?.makeFirstResponder(self)
    owner?.press(event)
  }

  override func mouseDragged(with event: NSEvent) { owner?.drag(event) }

  override func mouseUp(with event: NSEvent) { owner?.release(event) }
}

public final class PassageFooter: LiveView {
  private let label = AppLabel("", font: AppFont.body)
  private let confirm: AppButton

  public init(confirmLabel: String, onConfirm: @escaping () -> Void) {
    confirm = AppButton(confirmLabel, kind: .filled, onPress: onConfirm)
    super.init(frame: .zero)
    confirm.isTall = true
    confirm.setAccessibilityIdentifier("passage-confirm")
    _ = pin(row([label, spacer(), confirm], spacing: Spacing.medium), Insets(top: 0, left: 0, bottom: Spacing.large, right: 0))
  }

  public required init?(coder: NSCoder) { nil }

  public func show(_ selection: PassageSelection) {
    let text = selection.label
    label.setText(text ?? "Ningún versículo elegido")
    label.font = text == nil ? AppFont.body : AppFont.semibold(14)
    label.color = { text == nil ? $0.mutedText : $0.text }
    confirm.isEnabled = text != nil
    NSAccessibility.post(
      element: label, notification: .announcementRequested,
      userInfo: [.announcement: label.stringValue, .priority: NSAccessibilityPriorityLevel.medium.rawValue])
  }
}
