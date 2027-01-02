import AppKit
import Core

public final class MarkRowView: NSTableRowView {
  public var isMarked = false { didSet { if isMarked != oldValue { needsDisplay = true } } }

  public override func drawBackground(in dirtyRect: NSRect) {}

  public override func drawSelection(in dirtyRect: NSRect) {}

  public override func draw(_ dirtyRect: NSRect) {
    super.draw(dirtyRect)
    guard isMarked else { return }
    let path = NSBezierPath(
      roundedRect: bounds.insetBy(dx: Spacing.small + 1, dy: 1), xRadius: Spacing.controlRadius, yRadius: Spacing.controlRadius)
    path.lineWidth = 2
    palette.text.setStroke()
    path.stroke()
  }
}

public final class MarkableTable: NSScrollView, NSTableViewDataSource, NSTableViewDelegate {
  private let table = NSTableView()
  private let marks: MarkController
  private var items: [Markable] = []
  private var query = ""
  private var startsAtFirst = false
  private var count = 0
  private var subscription: Subscription?
  private let makeRow: (Int, NSView?) -> NSView
  public weak var searchField: NSView?

  public init(marks: MarkController, makeRow: @escaping (Int, NSView?) -> NSView) {
    self.marks = marks
    self.makeRow = makeRow
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    drawsBackground = false
    hasVerticalScroller = true
    autohidesScrollers = true
    borderType = .noBorder
    let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("row"))
    table.addTableColumn(column)
    table.headerView = nil
    table.backgroundColor = .clear
    table.intercellSpacing = NSSize(width: 0, height: 2)
    table.selectionHighlightStyle = .none
    table.usesAutomaticRowHeights = true
    table.columnAutoresizingStyle = .uniformColumnAutoresizingStyle
    table.focusRingType = .none
    table.refusesFirstResponder = true
    table.dataSource = self
    table.delegate = self
    documentView = table
    subscription = marks.store.observeChanges { [weak self] marked in self?.markChanged(marked) }
  }

  public required init?(coder: NSCoder) { nil }

  deinit { marks.hideGroup(self) }

  public override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    if window == nil { marks.hideGroup(self) } else { marks.showGroup(self, items, searchField: searchField) }
  }

  public func show(_ next: [Markable], count: Int, query: String = "") {
    let before = items
    items = next
    self.count = count
    if window != nil { marks.showGroup(self, next, searchField: searchField) }
    table.reloadData()
    if query != self.query {
      self.query = query
      startsAtFirst = !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      markLater(startsAtFirst ? next.first?.id : nil)
      if count > 0 { table.scrollRowToVisible(0) }
      return
    }
    keepMark(before)
  }

  public func reloadRows() { table.reloadData() }

  public func numberOfRows(in tableView: NSTableView) -> Int { count }

  public func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
    let reused = tableView.makeView(withIdentifier: NSUserInterfaceItemIdentifier("cell"), owner: nil)
    let view = makeRow(row, reused)
    view.identifier = NSUserInterfaceItemIdentifier("cell")
    return view
  }

  public func tableView(_ tableView: NSTableView, rowViewForRow row: Int) -> NSTableRowView? {
    let view = MarkRowView()
    view.isMarked = row < items.count && items[row].id == marks.id
    return view
  }

  public func tableView(_ tableView: NSTableView, shouldSelectRow row: Int) -> Bool { false }

  public override func mouseDown(with event: NSEvent) {
    marks.clear()
    super.mouseDown(with: event)
  }

  private func keepMark(_ before: [Markable]) {
    guard !items.isEmpty else { return }
    let marked = marks.id
    let isFirst = marked == nil || marked == before.first?.id
    if startsAtFirst && isFirst {
      if marked != items.first?.id { markLater(items.first?.id) }
      return
    }
    guard let index = before.firstIndex(where: { $0.id == marked }), !items.contains(where: { $0.id == marked }) else { return }
    markLater(items[min(index, items.count - 1)].id)
  }

  private func markLater(_ id: AnyHashable?) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self, self.window != nil else { return }
      self.marks.id = id
    }
  }

  private func markChanged(_ marked: AnyHashable?) {
    for row in 0..<table.numberOfRows {
      (table.rowView(atRow: row, makeIfNecessary: false) as? MarkRowView)?.isMarked =
        row < items.count && items[row].id == marked
    }
    guard let id = marked, let index = items.firstIndex(where: { $0.id == id }) else { return }
    table.scrollRowToVisible(index)
  }
}
