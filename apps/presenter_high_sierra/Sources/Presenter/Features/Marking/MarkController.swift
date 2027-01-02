import AppKit
import Core

public final class MarkController {
  private struct Group {
    let order: Int
    let items: [Markable]
    weak var searchField: NSView?
  }

  public let store = Store<AnyHashable?>(nil)
  private var groups: [ObjectIdentifier: Group] = [:]
  private var nextOrder = 0

  public init() {}

  public var id: AnyHashable? {
    get { store.value }
    set { if newValue != store.value { store.set(newValue) } }
  }

  private var active: Group? {
    groups.values.filter { !$0.items.isEmpty }.max { $0.order < $1.order }
  }

  public var hasItems: Bool { active != nil }

  public var isSearching: Bool {
    guard let field = active?.searchField, let window = field.window,
      let editor = window.firstResponder as? NSTextView
    else { return false }
    return editor.delegate as? NSView === field
  }

  public var marked: Markable? { active?.items.first { $0.id == store.value } }

  public func showGroup(_ owner: AnyObject, _ items: [Markable], searchField: NSView? = nil) {
    let key = ObjectIdentifier(owner)
    let order = groups[key]?.order ?? nextOrderValue()
    groups[key] = Group(order: order, items: items, searchField: searchField)
  }

  public func hideGroup(_ owner: AnyObject) { groups[ObjectIdentifier(owner)] = nil }

  public func clear() { id = nil }

  public func move(_ step: Int) {
    guard let items = active?.items, !items.isEmpty else { return }
    let next: Int
    if let current = items.firstIndex(where: { $0.id == store.value }) {
      next = min(max(current + step, 0), items.count - 1)
    } else {
      next = step > 0 ? 0 : items.count - 1
    }
    id = items[next].id
  }

  private func nextOrderValue() -> Int {
    nextOrder += 1
    return nextOrder
  }
}
