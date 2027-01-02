public enum Appearance: String, CaseIterable {
  case system, light, dark
}

public enum ImageShade: Int, CaseIterable {
  case quarter = 25
  case half = 50
  case threeQuarters = 75
  case full = 100

  public var percent: Int { rawValue }
  public var factor: Double { Double(rawValue) / 100 }

  public static func tryFromPercent(_ percent: JSON?) -> ImageShade? {
    percent?.int.flatMap(ImageShade.init(rawValue:))
  }
}

public enum OutputTextSize: Int, CaseIterable {
  case seventy = 70
  case eighty = 80
  case ninety = 90
  case normal = 100
  case oneHundredTen = 110
  case oneHundredTwenty = 120
  case oneHundredThirty = 130

  public var percent: Int { rawValue }
  public var factor: Double { Double(rawValue) / 100 }

  public static func tryFromPercent(_ percent: JSON?) -> OutputTextSize? {
    percent?.int.flatMap(OutputTextSize.init(rawValue:))
  }
}
