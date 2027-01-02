import Core
import Foundation

public final class Later {
  private var timer: Timer?

  public init() {}

  deinit { timer?.invalidate() }

  public var isWaiting: Bool { timer != nil }

  public func run(after seconds: TimeInterval, _ action: @escaping () -> Void) {
    cancel()
    timer = Timer.scheduledTimer(withTimeInterval: seconds, repeats: false) { [weak self] _ in
      self?.timer = nil
      action()
    }
  }

  public func cancel() {
    timer?.invalidate()
    timer = nil
  }
}

public final class Changes<State: Equatable> {
  private var subscription: Subscription?

  public init(_ store: Store<State>, _ listener: @escaping (State, State) -> Void) {
    var before = store.value
    subscription = store.observeChanges { after in
      let previous = before
      before = after
      if previous != after { listener(previous, after) }
    }
  }
}
