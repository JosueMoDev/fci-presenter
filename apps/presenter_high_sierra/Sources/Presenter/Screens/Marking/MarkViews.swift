import AppKit
import Core

public final class MarkGroup {
  private let marks: MarkController
  private var items: [Markable] = []
  private weak var searchField: NSView?
  private var startsAtFirst = false
  private var query = ""
  private var isShown = false

  public init(marks: MarkController, searchField: NSView? = nil) {
    self.marks = marks
    self.searchField = searchField
  }

  deinit { marks.hideGroup(self) }

  public func attach(isInWindow: Bool) {
    isShown = isInWindow
    if isInWindow { marks.showGroup(self, items, searchField: searchField) } else { marks.hideGroup(self) }
  }

  public func show(_ next: [Markable], query nextQuery: String = "") {
    let before = items
    items = next
    if isShown { marks.showGroup(self, next, searchField: searchField) }
    if nextQuery != query {
      query = nextQuery
      startsAtFirst = !nextQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      markLater(startsAtFirst ? next.first?.id : nil)
      return
    }
    keepMark(before)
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
      guard let self = self, self.isShown else { return }
      self.marks.id = id
    }
  }
}

public final class MarkGroupView: LiveView {
  public let group: MarkGroup

  public init(marks: MarkController, searchField: NSView? = nil) {
    group = MarkGroup(marks: marks, searchField: searchField)
    super.init(frame: .zero)
  }

  public required init?(coder: NSCoder) { nil }

  public override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    group.attach(isInWindow: window != nil)
  }
}

public final class MarkFrame: LiveView {
  private static let width: CGFloat = 2

  public let id: AnyHashable
  private let border = OverlayBox { _ in BoxLook() }
  private var isMarked = false

  public init(marks: MarkController, id: AnyHashable, child: NSView) {
    self.id = id
    super.init(frame: .zero)
    _ = pin(child)
    addSubview(border)
    border.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      border.leadingAnchor.constraint(equalTo: leadingAnchor), border.trailingAnchor.constraint(equalTo: trailingAnchor),
      border.topAnchor.constraint(equalTo: topAnchor), border.bottomAnchor.constraint(equalTo: bottomAnchor),
    ])
    watch(marks.store) { [weak self] marked in self?.show(marked == id) }
  }

  public required init?(coder: NSCoder) { nil }

  private func show(_ marked: Bool) {
    let wasMarked = isMarked
    isMarked = marked
    border.look = { palette in
      var look = BoxLook(border: marked ? palette.text : nil, radius: Spacing.controlRadius)
      look.borderWidth = MarkFrame.width
      return look
    }
    border.setAccessibilityElement(false)
    setAccessibilityIdentifier(marked ? "marked-item" : nil)
    guard marked && !wasMarked else { return }
    DispatchQueue.main.async { [weak self] in
      guard let self = self, self.isMarked else { return }
      _ = self.scrollToVisible(self.bounds)
    }
  }
}

public final class OverlayBox: BoxView {
  public override func hitTest(_ point: NSPoint) -> NSView? { nil }
}
