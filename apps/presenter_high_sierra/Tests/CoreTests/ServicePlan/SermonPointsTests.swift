import Core
import XCTest

private let sermon = Sermon(
  topic: " La fe ",
  points: [
    SermonPoint(id: "a", text: "Creer", marks: [TextMark(format: .bold, start: 0, end: 5)], subpoints: [StyledText("Hebreos 11")]),
    SermonPoint(id: "b", text: "Esperar"), SermonPoint(id: "c", text: "Actuar"),
  ])

private func fragmentsIn(_ mode: PointsMode) -> [Fragment] { sermon.with(pointsMode: mode).pointsContent().fragments }

private func numbersIn(_ mode: PointsMode) -> [[Int]] { fragmentsIn(mode).map { ($0.points?.points ?? []).map { $0.number } } }

final class SermonPointsTests: XCTestCase {
  func test053RF6EachWayShowsItsPointsWithTheirOwnNumber() {
    XCTAssertEqual(numbersIn(.oneByOne), [[1], [2], [3]])
    XCTAssertEqual(numbersIn(.adding), [[1], [1, 2], [1, 2, 3]])
    XCTAssertEqual(numbersIn(.together), [[1, 2, 3]])
  }

  func test053RF6OnlyTheOnesAlreadyShownAreDimmed() {
    let last = fragmentsIn(.adding).last?.points

    XCTAssertEqual(last?.points.map { $0.isPast }, [true, true, false])
    XCTAssertEqual(last?.topic, "La fe")
    let together = fragmentsIn(.together)
    XCTAssertEqual(together.count, 1)
    XCTAssertEqual(together.first?.points?.points.contains { $0.isPast }, false)
    XCTAssertEqual(together.first?.text, "Creer\nEsperar\nActuar")
  }

  func test053RF6TheLivePointIsFoundInEachWay() {
    XCTAssertEqual(sermon.fragmentIdOf("b"), "b")
    let together = sermon.with(pointsMode: .together)
    XCTAssertEqual(together.pointsContent().fragments.map { $0.id }, [together.fragmentIdOf("b")])
    XCTAssertTrue(Sermon(pointsMode: .together).pointsContent().fragments.isEmpty)
  }

  func test046CA03TheNumberFollowsTheOrder() {
    let fragments = fragmentsIn(.adding)

    XCTAssertEqual(fragments.map { $0.citation }, ["Punto 1", "Punto 2", "Punto 3"])
    XCTAssertEqual(fragments.map { $0.text }, ["Creer", "Esperar", "Actuar"])
    XCTAssertTrue(fragments.allSatisfy { $0.layout == .point })
  }

  func test046CA10ALivePointTravelsToTheOutputs() throws {
    for mode in PointsMode.allCases {
      let content = sermon.with(pointsMode: mode).pointsContent()
      let state = ProjectionState(liveContent: content, liveFragment: content.fragments.first)
      XCTAssertEqual(try ProjectionState(json: state.toJson()), state, mode.rawValue)
    }
  }

  func test053RF9TheDesignOfTheCardTravelsToTheOutputs() throws {
    for design in CardDesign.allCases {
      let card = Sermon(topic: "La fe", design: design).toProjectable()
      XCTAssertEqual(card.fragments.count, 1)
      let state = ProjectionState(liveContent: card, liveFragment: card.fragments.first)
      XCTAssertEqual(try ProjectionState(json: state.toJson()), state, design.rawValue)
      XCTAssertEqual(card.fragments.first?.design, design)
    }
  }

  func test053RF3TheExplanationOfBeforeIsASubpoint() {
    let points = SermonPoint.listFromJson([
      ["id": "a", "text": "Creer", "detail": "Hebreos 11"], ["id": "b", "text": "Esperar", "detail": " "],
    ])

    XCTAssertEqual(points.first?.subpoints, [StyledText("Hebreos 11")])
    XCTAssertEqual(points.last?.subpoints, [])
    XCTAssertEqual(SermonPoint.listFromJson(.array(sermon.points.map { $0.toJson() })), sermon.points)
  }

  func test046CA09ThePointsDoNotCompleteNorEnableTheCard() {
    let points = sermon.with(topic: "")

    XCTAssertFalse(points.hasCard)
    XCTAssertFalse(points.isEmpty)
    XCTAssertFalse(points.isComplete)
    XCTAssertTrue(Sermon(topic: "La fe").hasCard)
    XCTAssertTrue(Sermon().isEmpty)
    XCTAssertTrue(Sermon(design: .top).isEmpty)
  }

  func test053RF2TheTitleGoesBeforeTheNameNeverAlone() {
    let ana = Sermon().withPreacher("Ana López")

    XCTAssertEqual(ana.fullPreacher, "Hermano Ana López")
    XCTAssertEqual(ana.with(title: .some(.womanPastor)).fullPreacher, "Pastora Ana López")
    XCTAssertEqual(ana.withPreacher(" ").fullPreacher, "")
    let old = Sermon(preacher: "Ana Ruiz")
    XCTAssertNil(old.shownTitle)
    XCTAssertEqual(old.withPreacher("Ana R").fullPreacher, "Ana R")
  }

  func test053RF2ATitleWrittenByHandIsRecognized() {
    let cases: [(String, PreacherTitle?, String)] = [
      ("Hna. Yami", .sister, "Yami"), ("hermana Yami", .sister, "Yami"), ("Hrn Luis", .brother, "Luis"), ("Hno.Luis", .brother, "Luis"),
      ("Pastor Juan Pérez", .pastor, "Juan Pérez"), ("PASTORA Ana", .womanPastor, "Ana"), ("Pastor", nil, "Pastor"),
      ("Pastoriza Gil", nil, "Pastoriza Gil"), ("Ana Ruiz", nil, "Ana Ruiz"),
    ]
    for (written, title, name) in cases {
      let separated = PreacherTitle.separate(written)
      XCTAssertEqual(separated.title, title, written)
      XCTAssertEqual(separated.name, name, written)
    }
  }

  func test053RF4WhatIsLiveAfterSaving() {
    let live = sermon.pointsContent()
    let after = { (changed: Sermon, shown: Fragment, from: ProjectableContent?) in changed.pointsAfter(from ?? live, shown)?.fragmentId }

    XCTAssertEqual(after(sermon, live.fragments[1], nil), "b")
    let together = sermon.with(pointsMode: .together)
    XCTAssertEqual(after(together, live.fragments[1], nil), together.fragmentIdOf("b"))
    let all = together.pointsContent()
    XCTAssertEqual(all.fragments.count, 1)
    XCTAssertEqual(after(sermon, all.fragments[0], all), "a")
    XCTAssertNil(after(sermon.with(points: []), live.fragments[1], nil))
    var fewer = sermon.points
    fewer.remove(at: 1)
    let kept = sermon.with(points: fewer).pointsAfter(live, live.fragments[1])
    XCTAssertEqual(kept?.fragmentId, "b")
    XCTAssertEqual(kept?.content.fragments.map { $0.id }, ["a", "b", "c"])
  }
}
