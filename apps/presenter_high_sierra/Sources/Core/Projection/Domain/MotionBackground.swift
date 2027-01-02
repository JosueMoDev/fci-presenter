public struct MotionBackground: Hashable {
  public let motion: BackgroundMotion
  public let tempo: Tempo

  public init(motion: BackgroundMotion, tempo: Tempo) {
    self.motion = motion
    self.tempo = tempo
  }

  public static func tryFromJson(_ json: JSON?) -> MotionBackground? {
    guard let name = json?["motion"]?.string, let tempo = json?["tempo"],
      let motion = BackgroundMotion(rawValue: name), let read = Tempo.tryFromJson(tempo)
    else { return nil }
    return MotionBackground(motion: motion, tempo: read)
  }

  public func with(motion: BackgroundMotion? = nil, tempo: Tempo? = nil) -> MotionBackground {
    MotionBackground(motion: motion ?? self.motion, tempo: tempo ?? self.tempo)
  }

  public func toJson() -> JSON {
    ["motion": .string(motion.rawValue), "tempo": tempo.toJson()]
  }
}
