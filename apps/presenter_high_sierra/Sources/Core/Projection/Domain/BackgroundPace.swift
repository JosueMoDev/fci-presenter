import Foundation

public enum BackgroundPace: String, CaseIterable {
  case halfMinute, oneMinute, fiveMinutes, tenMinutes, eachSong, eachLine

  public var duration: TimeInterval? {
    switch self {
    case .halfMinute: return 30
    case .oneMinute: return 60
    case .fiveMinutes: return 300
    case .tenMinutes: return 600
    case .eachSong, .eachLine: return nil
    }
  }
}
