import AppKit
import Core

private struct BookRow {
  let height: CGFloat
  let book: BibleBook?
  let label: String
}

public final class BookTile: NSView, PaletteObserver {
  private let name = AppLabel("", font: AppFont.regular(15))
  private var isSelected = false
  private var onSelect: (() -> Void)?

  public init() {
    super.init(frame: .zero)
    addSubview(name)
    name.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      name.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Spacing.medium),
      name.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -Spacing.medium),
      name.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
    setAccessibilityElement(true)
    setAccessibilityRole(.button)
  }

  public required init?(coder: NSCoder) { nil }

  public func show(_ book: BibleBook, isSelected selected: Bool, onSelect select: @escaping () -> Void) {
    name.setText(book.name)
    isSelected = selected
    onSelect = select
    name.color = { selected ? $0.onAccent : $0.text }
    setAccessibilityLabel(book.name)
    setAccessibilitySelected(selected)
    setAccessibilityIdentifier("book-\(book.id)")
    needsDisplay = true
  }

  public func paletteDidChange() { needsDisplay = true }

  public override func draw(_ dirtyRect: NSRect) {
    guard isSelected else { return }
    palette.accent.setFill()
    NSBezierPath(roundedRect: bounds, xRadius: Spacing.controlRadius, yRadius: Spacing.controlRadius).fill()
  }

  public override func mouseDown(with event: NSEvent) {}

  public override func mouseUp(with event: NSEvent) {
    if bounds.contains(convert(event.locationInWindow, from: nil)) { onSelect?() }
  }

  public override func accessibilityPerformPress() -> Bool {
    onSelect?()
    return true
  }
}

public final class BookListView: NSScrollView, NSTableViewDataSource, NSTableViewDelegate {
  private static let bookHeight: CGFloat = 44
  private static let labelHeight: CGFloat = 32

  private let table = NSTableView()
  private var rows: [BookRow] = []
  private var books: [BibleBook] = []
  private var selected: BibleBook?
  private var isFiltered = false
  private let onSelect: (BibleBook) -> Void

  public init(onSelect: @escaping (BibleBook) -> Void) {
    self.onSelect = onSelect
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    drawsBackground = false
    hasVerticalScroller = true
    autohidesScrollers = true
    let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("book"))
    table.addTableColumn(column)
    table.headerView = nil
    table.backgroundColor = .clear
    table.intercellSpacing = .zero
    table.selectionHighlightStyle = .none
    table.columnAutoresizingStyle = .uniformColumnAutoresizingStyle
    table.refusesFirstResponder = true
    table.dataSource = self
    table.delegate = self
    documentView = table
    contentInsets = NSEdgeInsets(top: 0, left: Spacing.large, bottom: Spacing.large, right: Spacing.large)
  }

  public required init?(coder: NSCoder) { nil }

  public func show(books next: [BibleBook], selected nextSelected: BibleBook?, isFiltered filtered: Bool) {
    let hasNewBooks = next != books || filtered != isFiltered
    let selectionChanged = nextSelected != selected
    books = next
    isFiltered = filtered
    selected = nextSelected
    if hasNewBooks { rows = BookListView.rowsOf(next, isFiltered: filtered) }
    table.reloadData()
    if hasNewBooks || selectionChanged {
      DispatchQueue.main.async { [weak self] in self?.revealSelected(rowsAround: hasNewBooks ? 3 : 1) }
    }
  }

  private static func rowsOf(_ books: [BibleBook], isFiltered: Bool) -> [BookRow] {
    if isFiltered { return books.map { BookRow(height: bookHeight, book: $0, label: $0.name) } }
    return [(Testament.old, "Antiguo Testamento"), (Testament.newer, "Nuevo Testamento")].flatMap { testament, label in
      [BookRow(height: labelHeight, book: nil, label: label)]
        + books.filter { $0.testament == testament }.map { BookRow(height: bookHeight, book: $0, label: $0.name) }
    }
  }

  private func revealSelected(rowsAround: Int) {
    guard let index = rows.firstIndex(where: { $0.book != nil && $0.book == selected }) else { return }
    let top = rows.prefix(index).reduce(0) { $0 + $1.height }
    let space = CGFloat(rowsAround) * BookListView.bookHeight
    revealRange(self, top: top - space - contentInsets.top, bottom: top + BookListView.bookHeight + space)
  }

  public func numberOfRows(in tableView: NSTableView) -> Int { rows.count }

  public func tableView(_ tableView: NSTableView, heightOfRow row: Int) -> CGFloat { rows[row].height }

  public func tableView(_ tableView: NSTableView, shouldSelectRow row: Int) -> Bool { false }

  public func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
    let item = rows[row]
    guard let book = item.book else {
      let holder = FlippedView()
      let label = AppLabel.overline(item.label)
      holder.addSubview(label)
      label.translatesAutoresizingMaskIntoConstraints = false
      NSLayoutConstraint.activate([
        label.leadingAnchor.constraint(equalTo: holder.leadingAnchor), label.centerYAnchor.constraint(equalTo: holder.centerYAnchor),
      ])
      return holder
    }
    let tile = (tableView.makeView(withIdentifier: NSUserInterfaceItemIdentifier("tile"), owner: nil) as? BookTile) ?? BookTile()
    tile.identifier = NSUserInterfaceItemIdentifier("tile")
    tile.show(book, isSelected: book == selected) { [weak self] in self?.onSelect(book) }
    return tile
  }
}
