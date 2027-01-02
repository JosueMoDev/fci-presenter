import Foundation

public final class Subscription {
  private var stop: (() -> Void)?

  public init(_ stop: @escaping () -> Void) {
    self.stop = stop
  }

  public func cancel() {
    stop?()
    stop = nil
  }

  deinit { cancel() }
}

public final class Feed<Value> {
  private var listeners: [Int: (Value) -> Void] = [:]
  private var nextKey = 0
  private let onFirstListener: ((Feed<Value>) -> Void)?
  private var hasStarted = false
  private var kept: [AnyObject] = []

  public init(onFirstListener: ((Feed<Value>) -> Void)? = nil) {
    self.onFirstListener = onFirstListener
  }

  public var hasListeners: Bool { !listeners.isEmpty }

  public func keep(_ resource: AnyObject) {
    kept.append(resource)
  }

  public func listen(_ listener: @escaping (Value) -> Void) -> Subscription {
    let key = nextKey
    nextKey += 1
    listeners[key] = listener
    if !hasStarted {
      hasStarted = true
      onFirstListener?(self)
    }
    return Subscription { [weak self] in self?.listeners[key] = nil }
  }

  public func send(_ value: Value) {
    for key in listeners.keys.sorted() {
      listeners[key]?(value)
    }
  }
}

public final class Store<State> {
  public private(set) var value: State
  private let changes = Feed<State>()

  public init(_ value: State) {
    self.value = value
  }

  public func set(_ newValue: State) {
    value = newValue
    changes.send(newValue)
  }

  public func update(_ change: (inout State) -> Void) {
    var copy = value
    change(&copy)
    set(copy)
  }

  public func observe(_ listener: @escaping (State) -> Void) -> Subscription {
    listener(value)
    return changes.listen(listener)
  }

  public func observeChanges(_ listener: @escaping (State) -> Void) -> Subscription {
    changes.listen(listener)
  }
}
