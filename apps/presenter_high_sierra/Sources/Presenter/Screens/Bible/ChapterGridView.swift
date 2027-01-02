import AppKit
import Core

public final class ChapterButton: NSView, PaletteObserver {
  private static let frameWidth: CGFloat = 2
  private static let gapSize: CGFloat = 3

  public let number: Int
  private let label: AppLabel
  private let isShown: Bool
  private let isMarked: Bool
  private let onOpen: () -> Void

  public init(number: Int, isShown: Bool, isMarked: Bool, onOpen: @escaping () -> Void) {
    self.number = number
    self.isShown = isShown
    self.isMarked = isMarked
    self.onOpen = onOpen
    label = AppLabel("\(number)", font: AppFont.semibold(14), color: { isShown ? $0.onAccent : $0.text })
    super.init(frame: .zero)
    addSubview(label)
    label.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      label.centerXAnchor.constraint(equalTo: centerXAnchor), label.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
    setAccessibilityElement(true)
    setAccessibilityRole(.button)
    setAccessibilityLabel("\(number)")
    setAccessibilitySelected(isMarked)
    setAccessibilityIdentifier(isMarked ? "marked-chapter" : "chapter-\(number)")
  }

  public required init?(coder: NSCoder) { nil }

  public func paletteDidChange() { needsDisplay = true }

  public override func draw(_ dirtyRect: NSRect) {
    var fill = bounds
    var radius = Spacing.controlRadius
    if isMarked {
      let frame = NSBezierPath(
        roundedRect: bounds.insetBy(dx: ChapterButton.frameWidth / 2, dy: ChapterButton.frameWidth / 2),
        xRadius: Spacing.controlRadius, yRadius: Spacing.controlRadius)
      frame.lineWidth = ChapterButton.frameWidth
      palette.accent.setStroke()
      frame.stroke()
      let inset = ChapterButton.frameWidth + ChapterButton.gapSize
      fill = bounds.insetBy(dx: inset, dy: inset)
      radius = Spacing.controlRadius - inset
    }
    (isShown ? palette.accent : palette.raised).setFill()
    NSBezierPath(roundedRect: fill, xRadius: radius, yRadius: radius).fill()
  }

  public override func mouseDown(with event: NSEvent) {}

  public override func mouseUp(with event: NSEvent) {
    if bounds.contains(convert(event.locationInWindow, from: nil)) { onOpen() }
  }

  public override func accessibilityPerformPress() -> Bool {
    onOpen()
    return true
  }
}

public final class ChapterGridView: NSScrollView {
  public static let columns = 6
  private static let aspectRatio: CGFloat = 1.3

  private let grid = ChapterGridDocument()
  private var shownKey: String?

  public init() {
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    drawsBackground = false
    hasVerticalScroller = true
    autohidesScrollers = true
    documentView = grid
    grid.autoresizingMask = [.width]
  }

  public required init?(coder: NSCoder) { nil }

  public func show(book: BibleBook, shownNumber: Int?, markedNumber: Int?, onOpen: @escaping (Int) -> Void) {
    let key = "\(book.id)|\(shownNumber ?? 0)|\(markedNumber ?? 0)"
    guard key != shownKey else { return }
    let isNewBook = shownKey?.hasPrefix("\(book.id)|") != true
    shownKey = key
    grid.buttons.forEach { $0.removeFromSuperview() }
    grid.buttons = (0..<book.chapterCount).map { index in
      let number = index + 1
      return ChapterButton(number: number, isShown: number == shownNumber, isMarked: number == markedNumber) { onOpen(number) }
    }
    grid.buttons.forEach { grid.addSubview($0) }
    grid.frame.size.width = contentView.bounds.width
    grid.arrange()
    if isNewBook { contentView.scroll(to: .zero) }
    DispatchQueue.main.async { [weak self] in self?.revealMarked(markedNumber) }
  }

  public override func tile() {
    super.tile()
    grid.frame.size.width = contentView.bounds.width
    grid.arrange()
  }

  private func revealMarked(_ marked: Int?) {
    guard let marked = marked, grid.frame.height > contentView.bounds.height else { return }
    let rowHeight = grid.rowHeight + Spacing.small
    let top = CGFloat((marked - 1) / ChapterGridView.columns) * rowHeight
    revealRange(self, top: top, bottom: top + rowHeight + Spacing.medium)
  }

  fileprivate static func sizeFor(width: CGFloat) -> CGSize {
    let cell = (width - Spacing.small * CGFloat(columns - 1)) / CGFloat(columns)
    return CGSize(width: cell, height: cell / aspectRatio)
  }
}

final class ChapterGridDocument: FlippedView {
  var buttons: [ChapterButton] = []
  private(set) var rowHeight: CGFloat = 0

  func arrange() {
    let cell = ChapterGridView.sizeFor(width: bounds.width)
    rowHeight = cell.height
    for (index, button) in buttons.enumerated() {
      let column = index % ChapterGridView.columns
      let line = index / ChapterGridView.columns
      button.frame = NSRect(
        x: CGFloat(column) * (cell.width + Spacing.small), y: CGFloat(line) * (cell.height + Spacing.small), width: cell.width,
        height: cell.height)
    }
    let lines = (buttons.count + ChapterGridView.columns - 1) / ChapterGridView.columns
    let height = CGFloat(lines) * cell.height + CGFloat(max(0, lines - 1)) * Spacing.small + Spacing.large
    if frame.height != height { frame.size.height = height }
  }
}
