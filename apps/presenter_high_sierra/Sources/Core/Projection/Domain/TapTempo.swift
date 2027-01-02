import Foundation

public struct TapTempo: Equatable {
  public static let minTaps = 4
  public static let slowest: Double = 40
  public static let fastest: Double = 180
  private static let maxTaps = 8
  private static let longestGap: TimeInterval = 2
  private static let shortestGap: TimeInterval = 0.2

  private let taps: [Date]

  public init(_ taps: [Date] = []) {
    self.taps = taps
  }

  public var count: Int { taps.count }

  public var beatsPerMinute: Double? {
    guard count >= TapTempo.minTaps, let first = taps.first, let last = taps.last else { return nil }
    var beats = Double(count - 1) * 60 / last.timeIntervalSince(first)
    while beats > TapTempo.fastest { beats /= 2 }
    while beats < TapTempo.slowest { beats *= 2 }
    return beats
  }

  public func tap(_ now: Date) -> TapTempo {
    guard let last = taps.last else { return TapTempo([now]) }
    let gap = now.timeIntervalSince(last)
    if gap < 0 || gap > TapTempo.longestGap { return TapTempo([now]) }
    if gap < TapTempo.shortestGap { return self }
    let all = taps + [now]
    return TapTempo(all.count > TapTempo.maxTaps ? Array(all.suffix(TapTempo.maxTaps)) : all)
  }
}
