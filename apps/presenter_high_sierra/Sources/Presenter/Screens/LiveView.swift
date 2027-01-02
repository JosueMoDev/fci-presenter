import AppKit
import Core

open class LiveView: FlippedView, PaletteObserver {
  private var subscriptions: [Subscription] = []

  public override init(frame: NSRect = .zero) {
    super.init(frame: frame)
    translatesAutoresizingMaskIntoConstraints = false
  }

  public required init?(coder: NSCoder) { nil }

  public func watch<State>(_ store: Store<State>, _ action: @escaping (State) -> Void) {
    subscriptions.append(store.observe(action))
  }

  public func watchChanges<State>(_ store: Store<State>, _ action: @escaping (State) -> Void) {
    subscriptions.append(store.observeChanges(action))
  }

  public func watch<State: Equatable, Part: Equatable>(
    _ store: Store<State>, _ part: @escaping (State) -> Part, _ action: @escaping (Part) -> Void
  ) {
    var last: Part?
    subscriptions.append(
      store.observe { state in
        let current = part(state)
        guard current != last else { return }
        last = current
        action(current)
      })
  }

  public func onChange<State>(_ store: Store<State>, _ action: @escaping () -> Void) {
    subscriptions.append(store.observeChanges { _ in action() })
  }

  public func keep(_ subscription: Subscription) { subscriptions.append(subscription) }

  public func stopWatching() {
    subscriptions.forEach { $0.cancel() }
    subscriptions = []
  }

  open func paletteDidChange() {}
}

public final class ToastView: BoxView {
  public static let duration: TimeInterval = 4
  private let label = AppLabel("", font: AppFont.regular(14), color: { $0.text }, lines: 0)
  private let timer = Later()

  public init() {
    super.init { palette in BoxLook(fill: palette.raised, border: palette.border, radius: Spacing.controlRadius) }
    translatesAutoresizingMaskIntoConstraints = false
    _ = pin(label, Insets.symmetric(horizontal: Spacing.medium, vertical: 12))
    isHidden = true
    setAccessibilityRole(.staticText)
  }

  public required init?(coder: NSCoder) { nil }

  public func show(_ text: String, for seconds: TimeInterval = ToastView.duration) {
    label.setText(text)
    isHidden = false
    NSAccessibility.post(
      element: self, notification: .announcementRequested,
      userInfo: [.announcement: text, .priority: NSAccessibilityPriorityLevel.high.rawValue])
    timer.run(after: seconds) { [weak self] in self?.isHidden = true }
  }

  public func hide() {
    timer.cancel()
    isHidden = true
  }
}
