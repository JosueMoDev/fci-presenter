import Core
import XCTest

private let firstLine = Fragment(id: "line-1", text: "Primera frase\nSegunda frase")
private let secondLine = Fragment(id: "line-2", text: "Tercera frase")
private let thirdLine = Fragment(id: "line-3", text: "Cuarta frase")

private let song = ProjectableContent(
  origin: ContentOrigin(module: "songs", id: "song-1"), title: "Canción de ejemplo",
  fragments: [firstLine, secondLine, thirdLine])

private let verse = Fragment(id: "verse-16", text: "Texto de ejemplo del versículo", citation: "Juan 3:16", attribution: "RVR1960")

private let chapter = ProjectableContent(origin: ContentOrigin(module: "bible", id: "JHN.3"), title: "Juan 3", fragments: [verse])

private func apply(_ commands: [ProjectionCommand], from: ProjectionState = ProjectionState()) -> ProjectionState {
  commands.reduce(from, applyCommand)
}

private func songLiveAt(_ fragment: Fragment, mode: ProjectionMode = .normal) -> ProjectionState {
  apply([.project(content: song, fragmentId: fragment.id), .setMode(mode)])
}

private func roundTrip(_ state: ProjectionState) throws -> ProjectionState {
  let json = try XCTUnwrap(JSON.parse(state.toJson().data))
  return try ProjectionState(json: json)
}

final class ProjectionEngineTests: XCTestCase {
  func testStartsWithNothingLiveAndInNormalMode() {
    let state = ProjectionState()

    XCTAssertNil(state.liveContent)
    XCTAssertNil(state.liveFragment)
    XCTAssertEqual(state.mode, .normal)
  }

  func testCommandsComeFromTheOperatorByDefault() {
    let commands: [ProjectionCommand] = [.project(content: song, fragmentId: "line-1"), .next, .previous, .setMode(.black)]

    for command in commands {
      switch command {
      case .project(_, _, let origin), .replace(_, _, let origin), .next(let origin), .previous(let origin),
        .setMode(_, let origin), .clear(let origin):
        XCTAssertEqual(origin, .operator)
      }
    }
  }

  func testCA01PutsTheGivenFragmentLive() {
    let state = apply([.project(content: song, fragmentId: "line-2")])

    XCTAssertEqual(state.liveContent, song)
    XCTAssertEqual(state.liveFragment, secondLine)
  }

  func testCA01ReplacesThePreviousFragmentOfTheSameContent() {
    let state = apply([.project(content: song, fragmentId: "line-3"), .project(content: song, fragmentId: "line-1")])

    XCTAssertEqual(state.liveFragment, firstLine)
  }

  func testCA01ReplacesTheLiveContentWithAnotherOne() {
    let state = apply([.project(content: song, fragmentId: "line-1"), .project(content: chapter, fragmentId: "verse-16")])

    XCTAssertEqual(state.liveContent, chapter)
    XCTAssertEqual(state.liveFragment, verse)
  }

  func testCA01KeepsItsOwnCopyOfTheLiveContent() {
    var editableFragments = [firstLine, secondLine]
    let editableSong = ProjectableContent(origin: song.origin, title: song.title, fragments: editableFragments)
    let live = apply([.project(content: editableSong, fragmentId: "line-1")])

    editableFragments.removeAll()

    XCTAssertTrue(editableFragments.isEmpty)
    XCTAssertEqual(live.liveFragment, firstLine)
    XCTAssertEqual(apply([.next], from: live).liveFragment, secondLine)
  }

  func testCA02IgnoresAFragmentOfAnotherContent() {
    let before = songLiveAt(firstLine, mode: .black)

    let after = apply([.project(content: chapter, fragmentId: "line-2")], from: before)

    XCTAssertEqual(after, before)
  }

  func testCA02IgnoresAnUnknownFragmentWhenNothingIsLive() {
    let state = apply([.project(content: song, fragmentId: "unknown")])

    XCTAssertEqual(state, ProjectionState())
  }

  func testCA03NextMovesToTheFollowingFragment() {
    let state = apply([.next], from: songLiveAt(firstLine))

    XCTAssertEqual(state.liveContent, song)
    XCTAssertEqual(state.liveFragment, secondLine)
  }

  func testCA03PreviousMovesToThePrecedingFragment() {
    let state = apply([.previous], from: songLiveAt(thirdLine))

    XCTAssertEqual(state.liveContent, song)
    XCTAssertEqual(state.liveFragment, secondLine)
  }

  func testCA04NextOnTheLastFragmentChangesNothingInEveryMode() {
    for mode in ProjectionMode.allCases {
      let before = songLiveAt(thirdLine, mode: mode)

      XCTAssertEqual(apply([.next], from: before), before, "\(mode)")
    }
  }

  func testCA04PreviousOnTheFirstFragmentChangesNothingInEveryMode() {
    for mode in ProjectionMode.allCases {
      let before = songLiveAt(firstLine, mode: mode)

      XCTAssertEqual(apply([.previous], from: before), before, "\(mode)")
    }
  }

  func testCA04BothChangeNothingWhenNothingIsLiveInEveryMode() {
    for mode in ProjectionMode.allCases {
      let before = apply([.setMode(mode)])

      XCTAssertEqual(apply([.next], from: before), before, "\(mode)")
      XCTAssertEqual(apply([.previous], from: before), before, "\(mode)")
    }
  }

  func testCA05ChangesToEachModeAndKeepsTheLiveFragment() {
    for mode in ProjectionMode.allCases {
      let state = apply([.setMode(mode)], from: songLiveAt(secondLine))

      XCTAssertEqual(state.mode, mode)
      XCTAssertEqual(state.liveContent, song)
      XCTAssertEqual(state.liveFragment, secondLine)
    }
  }

  func testCA05ChangesToEachModeWhenNothingIsLive() {
    for mode in ProjectionMode.allCases {
      let state = apply([.setMode(mode)])

      XCTAssertEqual(state.mode, mode)
      XCTAssertNil(state.liveFragment)
    }
  }

  func testCA06EachCommandLeavesTheHiddenModes() {
    let commands: [(String, ProjectionCommand)] = [
      ("Project", .project(content: song, fragmentId: "line-1")),
      ("Project on the live fragment", .project(content: song, fragmentId: "line-2")),
      ("Next", .next), ("Previous", .previous),
    ]
    for mode in [ProjectionMode.black, .textHidden] {
      for (name, command) in commands {
        let before = songLiveAt(secondLine, mode: mode)

        XCTAssertEqual(before.mode, mode)
        XCTAssertEqual(apply([command], from: before).mode, .normal, "\(name) leaves \(mode)")
      }
    }
  }

  func testCA07RestoresEachState() throws {
    let states: [(String, ProjectionState)] = [
      ("nothing live", ProjectionState()),
      ("nothing live in black", apply([.setMode(.black)])),
      ("a song line with hidden text", songLiveAt(secondLine, mode: .textHidden)),
      ("a verse with citation and attribution", apply([.project(content: chapter, fragmentId: "verse-16")])),
    ]
    for (name, state) in states {
      XCTAssertEqual(try roundTrip(state), state, name)
    }
  }

  func testCA07KeepsMovingThroughTheContentAfterBeingRestored() throws {
    let restored = try roundTrip(songLiveAt(firstLine))

    XCTAssertEqual(apply([.next], from: restored).liveFragment, secondLine)
  }
}
