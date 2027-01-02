import Core
import XCTest

private let settings = AppSettings(
  defaultVersionId: "NTV",
  theme: ProjectionTheme(family: .serif, thickness: .bold, scale: .small, tone: .lilac, placement: .justified, hasShadow: true),
  assetLocation: AssetLocation(path: "/usb", permission: "abc"))

final class AppSettingsTests: XCTestCase {
  func test023CA09TheTextSizesSurviveBeingSaved() {
    let sized = settings.with(outputTextSizes: ["monitor": .eighty, "tablet": .oneHundredTwenty])

    let saved = AppSettings(json: sized.toJson())

    XCTAssertEqual(saved, sized)
    XCTAssertEqual(saved.textSizeOf("monitor"), .eighty)
    XCTAssertEqual(saved.textSizeOf("tablet"), .oneHundredTwenty)
  }

  func test042CA08TheChosenAnimationSurvivesBeingSaved() {
    let animated = settings.with(animation: .stars)
    let damaged = animated.toJson().setting("animation", "claps")

    XCTAssertEqual(AppSettings(json: animated.toJson()), animated)
    XCTAssertEqual(AppSettings(json: damaged).animation, .confetti)
  }

  func test023ANewOutputStartsAtItsNormalSize() {
    XCTAssertEqual(AppSettings().textSizeOf("new"), .normal)
    XCTAssertEqual(OutputTextSize.allCases.map { $0.percent }, [70, 80, 90, 100, 110, 120, 130])
  }

  func test023CA10SettingsSavedBeforeThisFeatureLoseNothing() {
    XCTAssertEqual(AppSettings(json: settings.toJson().removing("outputTextSizes")), settings)
  }

  func test023CA10ADamagedSizeIsNormalAndKeepsTheOthers() {
    let read = AppSettings(
      json: settings.toJson().setting(
        "outputTextSizes", ["text": "big", "unknown": 75, "zero": 0, "removed": 60, "missing": nil, "monitor": 80]))

    for id in ["text", "unknown", "zero", "removed", "missing"] { XCTAssertEqual(read.textSizeOf(id), .normal, id) }
    XCTAssertEqual(read.textSizeOf("monitor"), .eighty)
    XCTAssertEqual(read.theme, settings.theme)
    XCTAssertEqual(AppSettings(json: settings.toJson().setting("outputTextSizes", 3)), settings)
  }

  func test024CA09TheShadesSurviveBeingSaved() {
    let shaded = settings.with(outputTextSizes: ["monitor": .eighty], outputImageShades: ["monitor": .half])

    let saved = AppSettings(json: shaded.toJson())

    XCTAssertEqual(saved, shaded)
    XCTAssertEqual(saved.imageShadeOf("monitor"), .half)
    XCTAssertEqual(saved.imageShadeOf("new"), .full)
    XCTAssertEqual(ImageShade.allCases.map { $0.percent }, [25, 50, 75, 100])
  }

  func test024CA10OlderOrDamagedShadesAreFullAndLoseNothing() {
    XCTAssertEqual(AppSettings(json: settings.toJson().removing("outputImageShades")), settings)
    let read = AppSettings(
      json: settings.toJson().setting("outputTextSizes", ["monitor": 80]).setting(
        "outputImageShades", ["text": "dark", "unknown": 40, "zero": 0, "missing": nil, "monitor": 25]))

    for id in ["text", "unknown", "zero", "missing"] { XCTAssertEqual(read.imageShadeOf(id), .full, id) }
    XCTAssertEqual(read.imageShadeOf("monitor"), .quarter)
    XCTAssertEqual(read.textSizeOf("monitor"), .eighty)
    XCTAssertEqual(AppSettings(json: settings.toJson().setting("outputImageShades", 3)), settings)
  }

  func testCA11TheSettingsSurviveBeingSaved() {
    XCTAssertEqual(AppSettings(json: settings.toJson()), settings)
    XCTAssertEqual(AppSettings(json: AppSettings().toJson()), AppSettings())
  }

  func testCA12UnknownValuesFallBackWithoutLosingTheOthers() {
    XCTAssertEqual(
      AppSettings(json: ["defaultVersionId": 7, "theme": ["family": "gothic", "tone": "cream", "hasShadow": "yes"]]),
      AppSettings(theme: ProjectionTheme(tone: .cream)))
    XCTAssertEqual(AppSettings(json: ["theme": 3]), AppSettings())
  }
}

final class AppearanceTests: XCTestCase {
  func testCA04TheAppearanceSurvivesBeingSaved() {
    for appearance in Appearance.allCases {
      let chosen = AppSettings(appearance: appearance)
      XCTAssertEqual(AppSettings(json: chosen.toJson()), chosen)
    }
  }

  func testCA09OlderSettingsAreKeptAndFollowTheComputer() {
    let older: JSON = ["defaultVersionId": "NTV", "theme": ["tone": "cream"], "assetLocation": ["path": "/usb", "permission": "abc"]]
    let expected = AppSettings(
      defaultVersionId: "NTV", theme: ProjectionTheme(tone: .cream), assetLocation: AssetLocation(path: "/usb", permission: "abc"))

    XCTAssertEqual(AppSettings(json: older), expected)
    XCTAssertEqual(AppSettings(json: older.setting("appearance", "sepia")), expected)
  }
}

final class TextToneTests: XCTestCase {
  func testCA11TheTextCanBeWhiteCreamOrLilac() {
    XCTAssertEqual(TextTone.allCases.map { $0.rawValue }, ["white", "cream", "lilac"])
  }

  func testCA12ASavedLeftBecomesCentered() {
    XCTAssertEqual(
      AppSettings(json: ["theme": ["tone": "cream", "placement": "left"]]), AppSettings(theme: ProjectionTheme(tone: .cream)))
  }

  func testCA12ASavedYellowBecomesWhiteAndTheRestIsKept() {
    XCTAssertEqual(
      AppSettings(json: ["defaultVersionId": "NTV", "theme": ["family": "serif", "tone": "yellow", "hasShadow": true], "appearance": "light"]),
      AppSettings(defaultVersionId: "NTV", theme: ProjectionTheme(family: .serif, hasShadow: true), appearance: .light))
  }
}
