public struct AppSettings: Hashable {
  public let defaultVersionId: String?
  public let theme: ProjectionTheme
  public let assetLocation: AssetLocation?
  public let appearance: Appearance
  public let outputTextSizes: [String: OutputTextSize]
  public let outputImageShades: [String: ImageShade]
  public let timerMinutes: Int
  public let exactTimer: Int?
  public let isAlarmOn: Bool
  public let animation: OccasionAnimation

  public init(
    defaultVersionId: String? = nil, theme: ProjectionTheme = ProjectionTheme(), assetLocation: AssetLocation? = nil,
    appearance: Appearance = .system, outputTextSizes: [String: OutputTextSize] = [:],
    outputImageShades: [String: ImageShade] = [:], timerMinutes: Int = ServiceClock.defaultMinutes,
    exactTimer: Int? = nil, isAlarmOn: Bool = true, animation: OccasionAnimation = .confetti
  ) {
    self.defaultVersionId = defaultVersionId
    self.theme = theme
    self.assetLocation = assetLocation
    self.appearance = appearance
    self.outputTextSizes = outputTextSizes
    self.outputImageShades = outputImageShades
    self.timerMinutes = timerMinutes
    self.exactTimer = exactTimer
    self.isAlarmOn = isAlarmOn
    self.animation = animation
  }

  public init(json: JSON) {
    let minutes = json["timerMinutes"]?.int
    let seconds = json["exactTimer"]?.int
    self.init(
      defaultVersionId: json["defaultVersionId"]?.string,
      theme: json["theme"].flatMap { $0.object != nil ? ProjectionTheme(json: $0) : nil } ?? ProjectionTheme(),
      assetLocation: AssetLocation.tryFromJson(json["assetLocation"]),
      appearance: json["appearance"]?.string.flatMap(Appearance.init(rawValue:)) ?? .system,
      outputTextSizes: AppSettings.perOutput(json["outputTextSizes"], OutputTextSize.tryFromPercent),
      outputImageShades: AppSettings.perOutput(json["outputImageShades"], ImageShade.tryFromPercent),
      timerMinutes: minutes.flatMap {
        ($0 >= ServiceClock.minMinutes && $0 <= ServiceClock.maxMinutes) ? $0 : nil
      } ?? ServiceClock.defaultMinutes,
      exactTimer: seconds.flatMap { ($0 >= ServiceClock.minSeconds && $0 <= ServiceClock.maxSeconds) ? $0 : nil },
      isAlarmOn: json["isAlarmOn"] != .bool(false),
      animation: json["animation"]?.string.flatMap(OccasionAnimation.init(rawValue:)) ?? .confetti)
  }

  public func with(
    defaultVersionId: String?? = nil, theme: ProjectionTheme? = nil, assetLocation: AssetLocation?? = nil,
    appearance: Appearance? = nil, outputTextSizes: [String: OutputTextSize]? = nil,
    outputImageShades: [String: ImageShade]? = nil, timerMinutes: Int? = nil, exactTimer: Int?? = nil,
    isAlarmOn: Bool? = nil, animation: OccasionAnimation? = nil
  ) -> AppSettings {
    AppSettings(
      defaultVersionId: defaultVersionId ?? self.defaultVersionId, theme: theme ?? self.theme,
      assetLocation: assetLocation ?? self.assetLocation, appearance: appearance ?? self.appearance,
      outputTextSizes: outputTextSizes ?? self.outputTextSizes,
      outputImageShades: outputImageShades ?? self.outputImageShades, timerMinutes: timerMinutes ?? self.timerMinutes,
      exactTimer: exactTimer ?? self.exactTimer, isAlarmOn: isAlarmOn ?? self.isAlarmOn,
      animation: animation ?? self.animation)
  }

  public var versionId: String { defaultVersionId ?? BibleVersion.defaultId }

  public var timerSeconds: Int { exactTimer ?? timerMinutes * 60 }

  public func textSizeOf(_ outputId: String) -> OutputTextSize { outputTextSizes[outputId] ?? .normal }

  public func imageShadeOf(_ outputId: String) -> ImageShade { outputImageShades[outputId] ?? .full }

  public func toJson() -> JSON {
    [
      "defaultVersionId": JSON(defaultVersionId),
      "theme": theme.toJson(),
      "assetLocation": assetLocation?.toJson() ?? .null,
      "appearance": .string(appearance.rawValue),
      "outputTextSizes": .object(outputTextSizes.mapValues { .int($0.percent) }),
      "outputImageShades": .object(outputImageShades.mapValues { .int($0.percent) }),
      "timerMinutes": .int(timerMinutes),
      "exactTimer": JSON(exactTimer),
      "isAlarmOn": .bool(isAlarmOn),
      "animation": .string(animation.rawValue),
    ]
  }

  private static func perOutput<Value>(_ json: JSON?, _ read: (JSON?) -> Value?) -> [String: Value] {
    guard let entries = json?.object else { return [:] }
    var values: [String: Value] = [:]
    for (id, percent) in entries {
      if let value = read(percent) { values[id] = value }
    }
    return values
  }
}
