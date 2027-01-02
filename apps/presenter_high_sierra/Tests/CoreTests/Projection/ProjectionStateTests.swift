import Core
import XCTest

private let clearedFragment = Fragment(id: "line-1", text: "Una línea")
private let clearedContent = ProjectableContent(
  origin: ContentOrigin(module: "songs", id: "song"), title: "Canción", fragments: [clearedFragment])

private func versionContent(_ name: String) -> ProjectableContent {
  ProjectableContent(
    origin: ContentOrigin(module: "bible", id: "\(name)/GEN.1"), title: name,
    fragments: ["verse-1", "verse-2"].map { Fragment(id: $0, text: "\(name) \($0)") })
}

private func stateJson(
  mode: JSON = "normal", liveFragmentId: JSON = "line-1",
  fragments: JSON = [["id": "line-1", "text": "Texto", "citation": nil, "attribution": nil]]
) -> JSON {
  [
    "mode": mode, "liveFragmentId": liveFragmentId,
    "liveContent": ["module": "songs", "id": "song-1", "title": "Canción", "fragments": fragments],
  ]
}

private let imageGroup = ServiceFile.images(
  id: "g", images: [NamedImage(name: "a.jpg", file: "servicio-a.jpg"), NamedImage(name: "b.jpg", file: "servicio-b.jpg")]
).with(interval: .some(.five))

final class ClearTests: XCTestCase {
  func testCA01ClearingLeavesNothingLiveFromEveryMode() {
    for mode in ProjectionMode.allCases {
      let live = ProjectionState(liveContent: clearedContent, liveFragment: clearedFragment, mode: mode)

      XCTAssertEqual(applyCommand(live, .clear), ProjectionState(), "\(mode)")
    }
  }

  func testCA06NothingComesBackAfterClearing() {
    let commands: [ProjectionCommand] = [.next, .previous, .setMode(.textHidden), .setMode(.normal)]

    XCTAssertEqual(commands.reduce(ProjectionState(), applyCommand), ProjectionState())
  }
}

final class ReplaceTests: XCTestCase {
  func testCA06ReplacingWhatIsLiveKeepsTheMode() {
    for mode in ProjectionMode.allCases {
      let live = applyCommand(applyCommand(ProjectionState(), .project(content: versionContent("A"), fragmentId: "verse-2")), .setMode(mode))

      let replaced = applyCommand(live, .replace(content: versionContent("B"), fragmentId: "verse-2"))

      XCTAssertEqual(replaced.liveFragment?.text, "B verse-2")
      XCTAssertEqual(replaced.mode, mode)
      XCTAssertEqual(applyCommand(live, .replace(content: versionContent("B"), fragmentId: "verse-9")), live)
    }
  }
}

final class FragmentLayoutTests: XCTestCase {
  func testCA03ALiveSermonCardComesBackAsACard() throws {
    let card = Sermon(topic: "La fe", preacher: "Ana").toProjectable()
    let state = ProjectionState(liveContent: card, liveFragment: card.fragments.first)

    XCTAssertEqual(card.fragments.count, 1)
    XCTAssertEqual(try ProjectionState(json: state.toJson()), state)
  }

  func testCA26ASessionSavedBeforeTheCardsIsStillRead() throws {
    let state = try ProjectionState(json: [
      "mode": "normal", "liveFragmentId": "line-1",
      "liveContent": [
        "module": "songs", "id": "song", "title": "Canta",
        "fragments": [["id": "line-1", "text": "Uno", "citation": nil, "attribution": nil]],
      ],
    ])

    XCTAssertEqual(state.liveFragment?.layout, .full)
  }
}

final class ProjectionStateJsonTests: XCTestCase {
  func testReadsValidData() throws {
    XCTAssertEqual(try ProjectionState(json: stateJson()).liveFragment?.text, "Texto")
  }

  func testRejectsDamagedData() {
    let damaged: [(String, JSON)] = [
      ("an unknown mode", stateJson(mode: "other")),
      ("a live fragment that does not exist", stateJson(liveFragmentId: "other")),
      ("a content without fragments", stateJson(fragments: nil)),
      ("an incomplete fragment", stateJson(fragments: [["id": "line-1"]])),
    ]
    for (name, json) in damaged {
      XCTAssertThrowsError(try ProjectionState(json: json), name) { XCTAssertTrue($0 is FormatError, name) }
    }
  }
}

final class SlideIntervalTests: XCTestCase {
  func test036CA01LosTiemposSon3_5Y10Segundos() {
    XCTAssertEqual(SlideInterval.allCases.map { $0.seconds }, [3, 5, 10])
    XCTAssertEqual(SlideInterval.tryFromSeconds(5), .five)
    XCTAssertNil(SlideInterval.tryFromSeconds(4))
    XCTAssertNil(SlideInterval.tryFromSeconds(nil))
  }

  func test036CA10ElTiempoViajaConLoQueEstaEnVivo() throws {
    let state = ProjectionState(liveContent: imageGroup, liveFragment: imageGroup.fragments.last)

    XCTAssertEqual(try ProjectionState(json: state.toJson()), state)
    XCTAssertEqual(state.toJson()["liveContent"]?["interval"], 5)
  }

  func test036CA02MoverOQuitarUnaImagenConservaElTiempo() {
    XCTAssertEqual(ServiceFile.moveImage(imageGroup, 0, 1).interval, .five)
    XCTAssertEqual(ServiceFile.withoutImage(imageGroup, 0).interval, .five)
  }

  func test036SoloUnGrupoDeImagenesPuedePasarSolo() {
    let pdf = ServiceFile.pdf(id: "p", name: "a.pdf", file: "servicio-p.pdf", pageCount: 3)

    XCTAssertTrue(ServiceFile.isGroup(imageGroup))
    XCTAssertFalse(ServiceFile.isGroup(ServiceFile.withoutImage(imageGroup, 0)))
    XCTAssertFalse(ServiceFile.isGroup(pdf))
  }
}
