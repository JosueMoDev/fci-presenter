import Foundation

public struct Tempo: Hashable {
  public static let calmBeatsPerMinute: Double = 60

  public let startedAt: Date
  public let beatsPerMinute: Double
  public let firstBeat: Double

  public init(startedAt: Date, beatsPerMinute: Double = Tempo.calmBeatsPerMinute, firstBeat: Double = 0) {
    self.startedAt = startedAt
    self.beatsPerMinute = beatsPerMinute
    self.firstBeat = firstBeat
  }

  public static func tryFromJson(_ json: JSON?) -> Tempo? {
    guard let startedAt = json?["startedAt"]?.int, let beats = json?["beatsPerMinute"]?.number,
      let firstBeat = json?["firstBeat"]?.number
    else { return nil }
    return Tempo(
      startedAt: Date(timeIntervalSince1970: TimeInterval(startedAt) / 1000),
      beatsPerMinute: beats,
      firstBeat: firstBeat)
  }

  public var isCalm: Bool { beatsPerMinute == Tempo.calmBeatsPerMinute }

  public func beatAt(_ now: Date) -> Double { firstBeat + beatsIn(now.timeIntervalSince(startedAt)) }

  public func beatsIn(_ elapsed: TimeInterval) -> Double {
    (elapsed * 1_000_000).rounded(.towardZero) / 60_000_000 * beatsPerMinute
  }

  public func following(_ beatsPerMinute: Double, _ beat: Date) -> Tempo {
    Tempo(startedAt: beat, beatsPerMinute: beatsPerMinute, firstBeat: beatAt(beat).rounded())
  }

  public func calmed(_ now: Date) -> Tempo { Tempo(startedAt: now, firstBeat: beatAt(now)) }

  public func toJson() -> JSON {
    [
      "startedAt": .int(Int((startedAt.timeIntervalSince1970 * 1000).rounded(.down))),
      "beatsPerMinute": .double(beatsPerMinute),
      "firstBeat": .double(firstBeat),
    ]
  }
}
