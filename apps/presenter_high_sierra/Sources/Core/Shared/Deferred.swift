import Foundation

public final class Deferred<Value> {
  public typealias Outcome = Result<Value, Error>

  private let lock = NSLock()
  private var outcome: Outcome?
  private var waiting: [(Outcome) -> Void] = []

  public init(_ start: (@escaping (Outcome) -> Void) -> Void) {
    start { [self] outcome in finish(outcome) }
  }

  public static func value(_ value: Value) -> Deferred<Value> {
    Deferred { finish in finish(.success(value)) }
  }

  public static func failure(_ error: Error) -> Deferred<Value> {
    Deferred { finish in finish(.failure(error)) }
  }

  public static func on(_ queue: DispatchQueue, _ work: @escaping () throws -> Value) -> Deferred<Value> {
    Deferred { finish in
      queue.async { finish(Outcome { try work() }) }
    }
  }

  public func whenDone(_ handle: @escaping (Outcome) -> Void) {
    lock.lock()
    guard let finished = outcome else {
      waiting.append(handle)
      lock.unlock()
      return
    }
    lock.unlock()
    DispatchQueue.main.async { handle(finished) }
  }

  public func onValue(_ handle: @escaping (Value) -> Void) {
    whenDone { outcome in
      if case .success(let value) = outcome { handle(value) }
    }
  }

  public func map<Next>(_ transform: @escaping (Value) throws -> Next) -> Deferred<Next> {
    Deferred<Next> { finish in
      whenDone { outcome in finish(outcome.flatMap { value in Result { try transform(value) } }) }
    }
  }

  public func then<Next>(_ transform: @escaping (Value) -> Deferred<Next>) -> Deferred<Next> {
    Deferred<Next> { finish in
      whenDone { outcome in
        switch outcome {
        case .success(let value): transform(value).whenDone(finish)
        case .failure(let error): finish(.failure(error))
        }
      }
    }
  }

  public func recover(_ transform: @escaping (Error) -> Value) -> Deferred<Value> {
    Deferred { finish in
      whenDone { outcome in
        switch outcome {
        case .success(let value): finish(.success(value))
        case .failure(let error): finish(.success(transform(error)))
        }
      }
    }
  }

  public func ignoringValue() -> Deferred<Void> { map { _ in () } }

  private func finish(_ finished: Outcome) {
    lock.lock()
    guard outcome == nil else {
      lock.unlock()
      return
    }
    outcome = finished
    let handlers = waiting
    waiting = []
    lock.unlock()
    guard !handlers.isEmpty else { return }
    DispatchQueue.main.async { handlers.forEach { $0(finished) } }
  }
}

extension Deferred {
  public static func sequence(_ steps: [() -> Deferred<Value>]) -> Deferred<[Value]> {
    steps.reduce(Deferred<[Value]>.value([])) { collected, next in
      collected.then { values in next().map { values + [$0] } }
    }
  }

  public static func all(_ items: [Deferred<Value>]) -> Deferred<[Value]> {
    items.reduce(Deferred<[Value]>.value([])) { collected, next in
      collected.then { values in next.map { values + [$0] } }
    }
  }
}

public struct TimedOut: Error {
  public init() {}
}

extension Deferred {
  public func timeout(_ seconds: TimeInterval) -> Deferred<Value> {
    Deferred { finish in
      whenDone(finish)
      DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { finish(.failure(TimedOut())) }
    }
  }
}
