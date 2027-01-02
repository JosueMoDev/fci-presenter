import Foundation

public enum ClockKind: String, CaseIterable {
  case timer, stopwatch
}

public struct ServiceClock: Hashable {
  public static let minMinutes = 1
  public static let maxMinutes = 60
  public static let defaultMinutes = 5
  public static let minSeconds = 1
  public static let maxSeconds = 86_400 - 1
  public static let endingSeconds = 10
  public static let origin = ContentOrigin(module: "clock", id: "clock")

  public let kind: ClockKind
  public let length: Int
  public let isStarted: Bool
  public let counted: TimeInterval
  public let runningSince: Date?

  public init(
    kind: ClockKind = .timer, length: Int = 0, isStarted: Bool = false, counted: TimeInterval = 0,
    runningSince: Date? = nil
  ) {
    self.kind = kind
    self.length = length
    self.isStarted = isStarted
    self.counted = counted
    self.runningSince = runningSince
  }

  public var isRunning: Bool { runningSince != nil }

  public func elapsedAt(_ now: Date) -> TimeInterval {
    guard let since = runningSince else { return counted }
    let running = now.timeIntervalSince(since)
    return running < 0 ? counted : counted + running
  }

  public func isFinishedAt(_ now: Date) -> Bool {
    isStarted && kind == .timer && elapsedAt(now) >= TimeInterval(length)
  }

  public func secondsAt(_ now: Date) -> Int {
    let elapsed = Int(elapsedAt(now).rounded(.towardZero))
    switch kind {
    case .stopwatch: return elapsed
    case .timer: return min(max(length - elapsed, 0), ServiceClock.maxSeconds)
    }
  }

  public func untilNextSecond(_ now: Date) -> TimeInterval {
    let micros = Int64((elapsedAt(now) * 1_000_000).rounded(.towardZero))
    return TimeInterval(1_000_000 - micros % 1_000_000) / 1_000_000
  }

  public func start(_ now: Date, minutes: Int = 0, seconds: Int = 0) -> ServiceClock {
    ServiceClock(
      kind: kind, length: min(max(minutes * 60 + seconds, ServiceClock.minSeconds), ServiceClock.maxSeconds),
      isStarted: true, runningSince: now)
  }

  public func pause(_ now: Date) -> ServiceClock {
    ServiceClock(kind: kind, length: length, isStarted: isStarted, counted: elapsedAt(now), runningSince: nil)
  }

  public func resume(_ now: Date) -> ServiceClock {
    guard isStarted && !isRunning else { return self }
    return ServiceClock(kind: kind, length: length, isStarted: isStarted, counted: counted, runningSince: now)
  }

  public func stop() -> ServiceClock { ServiceClock(kind: kind) }

  public func with(kind: ClockKind) -> ServiceClock {
    ServiceClock(kind: kind, length: length, isStarted: isStarted, counted: counted, runningSince: runningSince)
  }

  public static func contentOf(_ kind: ClockKind, _ seconds: Int) -> ProjectableContent {
    ProjectableContent(
      origin: origin, title: kind == .timer ? "Temporizador" : "Cronómetro",
      fragments: [Fragment(id: "time", text: textOf(seconds), layout: isEnding(kind, seconds) ? .clockEnding : .clock)])
  }

  public static func isEnding(_ kind: ClockKind, _ seconds: Int) -> Bool {
    kind == .timer && seconds <= endingSeconds
  }

  public static func textOf(_ seconds: Int) -> String {
    let two = { (number: Int) in number < 10 ? "0\(number)" : "\(number)" }
    let hours = seconds / 3600
    let minutes = seconds / 60 % 60
    let rest = two(seconds % 60)
    return hours > 0 ? "\(hours):\(two(minutes)):\(rest)" : "\(two(minutes)):\(rest)"
  }
}
