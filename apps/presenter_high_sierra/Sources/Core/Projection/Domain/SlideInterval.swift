import Foundation

public enum SlideInterval: Int, CaseIterable {
  case three = 3
  case five = 5
  case ten = 10

  public var seconds: Int { rawValue }

  public var duration: TimeInterval { TimeInterval(rawValue) }

  public static func tryFromSeconds(_ seconds: JSON?) -> SlideInterval? {
    seconds?.int.flatMap(SlideInterval.init(rawValue:))
  }
}
