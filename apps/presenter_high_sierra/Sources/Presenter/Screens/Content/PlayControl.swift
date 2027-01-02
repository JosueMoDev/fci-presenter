import AppKit
import Core

public final class PlayControl {
  private static let doubleClick: TimeInterval = 0.5

  private let context: AppContext
  private let content: ProjectableContent
  private let fragment: Fragment?
  private let stopsWhenLive: Bool
  private let label: String
  private let onChange: (String, AppIcon) -> Void
  private let justStarted = Later()
  private var isStoppable = false
  private var subscriptions: [Subscription] = []

  public init(
    context: AppContext, content: ProjectableContent, fragment: Fragment? = nil, stopsWhenLive: Bool = false, label: String,
    onChange: @escaping (String, AppIcon) -> Void
  ) {
    self.context = context
    self.content = content
    self.fragment = fragment
    self.stopsWhenLive = stopsWhenLive
    self.label = label
    self.onChange = onChange
    subscriptions = [
      context.projection.store.observe { [weak self] _ in self?.refresh() },
      context.outputs.store.observeChanges { [weak self] _ in self?.refresh() },
    ]
  }

  private func refresh() {
    let next = context.canStop(content, fragment: fragment, stopsWhenLive: stopsWhenLive)
    if next && !isStoppable { justStarted.run(after: PlayControl.doubleClick) {} }
    isStoppable = next
    onChange(next ? "Detener" : label, next ? .eraser : .play)
  }

  public func press() {
    if isStoppable && justStarted.isWaiting { return }
    context.playOrStop(content, fragment: fragment, stopsWhenLive: stopsWhenLive)
  }
}
