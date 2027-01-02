import Core
import XCTest

private func drawMany(_ images: [String], _ times: Int, seed: Int, shown: String? = nil) -> [String] {
  var random = SeededGenerator(seed: seed)
  var drawn: [String] = []
  var pending: [String] = []
  var last = shown
  for _ in 0..<times {
    let draw = drawImage(images: images, pending: pending, shown: last, random: &random)
    pending = draw.pending
    last = draw.image
    if let image = last { drawn.append(image) }
  }
  return drawn
}

private let start = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2027, month: 1, day: 1, hour: 10)) ?? Date()

private func tapped(_ gaps: [Int]) -> TapTempo {
  var now = start
  var taps = TapTempo().tap(now)
  for gap in gaps {
    now = now.addingTimeInterval(TimeInterval(gap) / 1000)
    taps = taps.tap(now)
  }
  return taps
}

final class BackgroundGroupTests: XCTestCase {
  func test043CA05AllOfThemComeOutBeforeAnyRepeats() {
    let images = ["a", "b", "c", "d"]
    for seed in 0..<200 {
      let drawn = drawMany(images, 12, seed: seed)

      XCTAssertEqual(Set(drawn.prefix(4)), Set(images))
      for index in 1..<drawn.count { XCTAssertNotEqual(drawn[index], drawn[index - 1]) }
      for name in images { XCTAssertTrue((2...4).contains(drawn.filter { $0 == name }.count)) }
    }
  }

  func test043CA05TheOneOnScreenWaitsForItsTurn() {
    for seed in 0..<50 {
      let drawn = drawMany(["a", "b", "c"], 3, seed: seed, shown: "a")

      XCTAssertNotEqual(drawn.first, "a")
      XCTAssertEqual(Set(drawn), ["a", "b", "c"])
    }
  }

  func test043CA09WithNothingElseToShowThereIsNoImage() {
    var random = SeededGenerator(seed: 1)

    XCTAssertNil(drawImage(images: ["a"], pending: [], shown: "a", random: &random).image)
  }

  func test043CA04TheTimesAre30s_1_5And10MinutesOrEachSong() {
    let seconds = BackgroundPace.allCases.filter { $0 != .eachLine }.map { $0.duration.map { Int($0) } }

    XCTAssertEqual(seconds, [30, 60, 300, 600, nil])
  }

  func test043CA10TheGroupTravelsWithTheSession() throws {
    for pace in BackgroundPace.allCases {
      let session = Session(
        projection: ProjectionState(), background: "image:a.jpg", backgroundGroup: BackgroundGroup(images: ["a.jpg", "b.jpg"], pace: pace))

      XCTAssertEqual(try Session(json: session.toJson()), session)
    }
  }

  func test043CA10AnOlderOrDamagedSessionStillOpens() throws {
    let old = Session(projection: ProjectionState(), background: "image:a.jpg")
    let json = old.toJson()

    XCTAssertNil(json["backgroundGroup"])
    XCTAssertEqual(try Session(json: json), old)
    let damaged: [JSON] = ["x", ["images": 3, "pace": "oneMinute"], ["images": ["a.jpg"], "pace": "oneMinute"]]
    for group in damaged {
      var fields = try XCTUnwrap(json.object)
      fields["backgroundGroup"] = group
      XCTAssertEqual(try Session(json: .object(fields)), old)
    }
  }

  func test043CA08OnlyAFileOrAVideoOnScreenCoversTheBackground() {
    let file = ServiceFile.pdf(id: "p", name: "a.pdf", file: "servicio-p.pdf", pageCount: 1)
    let state = ProjectionState(liveContent: file, liveFragment: file.fragments.first)

    XCTAssertTrue(state.coversBackground)
    XCTAssertFalse(state.with(mode: .textHidden).coversBackground)
    XCTAssertFalse(ProjectionState().coversBackground)
  }
}

final class MotionBackgroundTests: XCTestCase {
  func test045CA03FourTapsGiveTheSpeed() throws {
    XCTAssertNil(tapped([500, 500]).beatsPerMinute)
    XCTAssertEqual(try XCTUnwrap(tapped([500, 500, 500]).beatsPerMinute), 120, accuracy: 0.01)
    XCTAssertEqual(try XCTUnwrap(tapped([480, 520, 510, 490]).beatsPerMinute), 120, accuracy: 0.01)
  }

  func test045CA03TheLastTapsCorrectIt() throws {
    let taps = tapped(Array(repeating: 500, count: 6) + Array(repeating: 1000, count: 7))

    XCTAssertEqual(try XCTUnwrap(taps.beatsPerMinute), 60, accuracy: 0.01)
  }

  func test045CA04TapsFarApartStartOverAndABounceIsIgnored() {
    XCTAssertEqual(tapped([500, 500, 2100]).count, 1)
    XCTAssertEqual(tapped([500, 500, -500]).count, 1)
    XCTAssertEqual(tapped([500, 50, 450]).count, 3)
  }

  func test045CA06NoSpeedGoesBeyondThreeBeatsASecond() throws {
    for gap in [200, 250, 300, 333, 400, 700, 1500, 2000] {
      let speed = try XCTUnwrap(tapped([gap, gap, gap]).beatsPerMinute)
      XCTAssertTrue((TapTempo.slowest...TapTempo.fastest).contains(speed), "\(gap)")
    }
    XCTAssertLessThanOrEqual(TapTempo.fastest / 60, 3)
  }

  func test045CA03ANewSpeedLandsOnTheTapAndCalmingKeepsTheBeat() {
    let calm = Tempo(startedAt: start)
    let tap = start.addingTimeInterval(4.3)
    let fast = calm.following(120, tap)

    XCTAssertEqual(fast.beatAt(tap), 4)
    XCTAssertEqual(fast.beatAt(tap.addingTimeInterval(1)), 6)
    let again = fast.calmed(tap.addingTimeInterval(0.25))
    XCTAssertTrue(again.isCalm)
    XCTAssertEqual(again.beatAt(tap.addingTimeInterval(0.25)), 4.5)
  }

  func test050CA09WhatASongKeepsSurvivesAndDamageMeansNone() {
    let motion = SongBackground.motion(
      MotionBackground(motion: .wave, tempo: Tempo(startedAt: start, beatsPerMinute: 97.5, firstBeat: 3)), behind: nil)
    let images = SongBackground.images(BackgroundGroup(images: ["a.jpg", "b.jpg"], pace: .eachLine))

    for background in [motion, images] { XCTAssertEqual(SongBackground.tryFromJson(background.toJson()), background) }
    XCTAssertTrue(motion.imageNames.isEmpty)
    XCTAssertEqual(motion.renamed(["a.jpg": "z.jpg"]), motion)
    XCTAssertEqual(images.renamed(["a.jpg": "z.jpg"]).imageNames, ["z.jpg", "b.jpg"])
    let damaged: [JSON?] = [nil, "x", [:], ["motion": "x"], ["images": ["images": [], "pace": "oneMinute"]]]
    for json in damaged { XCTAssertNil(SongBackground.tryFromJson(json)) }
  }
}
