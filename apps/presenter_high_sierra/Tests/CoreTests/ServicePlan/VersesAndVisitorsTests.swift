import Core
import XCTest

private func verse(_ label: String, version: String = "RVR1960", book: String = "GEN", chapter: Int = 1) -> ProjectableContent {
  ProjectableContent(
    origin: ContentOrigin(module: "bible", id: "\(version)/\(book).\(chapter).\(label)"), title: "\(book) \(chapter):\(label) · \(version)",
    fragments: [])
}

private func added(_ verses: [ProjectableContent]) -> [String] {
  verses.reduce(ServicePlan()) { $0.add($1) }.items.map { $0.content.title }
}

private func visitors(_ count: Int) -> Visitors { Visitors(names: (0..<count).map { "Visita \($0 + 1)" }) }

final class VerseItemsTests: XCTestCase {
  func testCA11EachOrderBecomesASingleItem() {
    let orders = [
      ["1", "2", "3", "4", "5"], ["5", "4", "3", "2", "1"], ["1", "3", "5", "2", "4"], ["1-2", "4-5", "3"], ["2", "1-5", "3", "5"],
    ]
    for order in orders { XCTAssertEqual(added(order.map { verse($0) }), ["GEN 1:1-5 · RVR1960"], "\(order)") }
  }

  func testCA11TheItemKnowsAllItsVerses() {
    let plan = ServicePlan().add(verse("1")).add(verse("2"))

    XCTAssertEqual(plan.items.count, 1)
    XCTAssertEqual(plan.items.first?.content.origin.id, "RVR1960/GEN.1.1-2")
    XCTAssertEqual(plan.holderOf(verse("2")), plan.items.first?.content)
    XCTAssertNil(plan.holderOf(verse("3")))
  }

  func testCA11SeparateVersesChaptersBooksAndVersionsStayApart() {
    XCTAssertEqual(
      added([verse("1"), verse("3"), verse("2", chapter: 2), verse("2", book: "EXO"), verse("2", version: "NTV")]).count, 5)
  }

  func testCA11JoiningKeepsThePlaceOfTheFirstItem() {
    XCTAssertEqual(added([verse("1"), verse("9"), verse("3"), verse("2")]), ["GEN 1:1-3 · RVR1960", "GEN 1:9 · RVR1960"])
  }
}

final class VisitorsTests: XCTestCase {
  func test047CA01NamesComeByLineOrCommaWithoutRepeating() {
    let added = Visitors(names: ["Ana Ruiz"]).withNamesFrom("1. Luis,  ana   ruiz \r\nFamilia Pérez;Luis\n\n• José").withNamesFrom("jose")

    XCTAssertEqual(added.names, ["Ana Ruiz", "Luis", "Familia Pérez", "José", "jose"])
  }

  func test047CA02ANameChangesOrLeavesNeverBlankNorRepeated() {
    let some = Visitors(names: ["Ana", "Luis"])

    XCTAssertEqual(some.withName(0, " Ana  Ruiz ").names, ["Ana Ruiz", "Luis"])
    XCTAssertEqual(some.withName(0, "ANA").names, ["ANA", "Luis"])
    XCTAssertEqual(some.withName(0, " "), some)
    XCTAssertEqual(some.withName(0, "luis"), some)
    XCTAssertEqual(some.withoutName(0).names, ["Luis"])
  }

  func test047CA04CA07CA10FewComeOneByOneManyByThree() {
    XCTAssertTrue(Visitors().toProjectable().fragments.isEmpty)
    let cases: [(Int, [Int])] = [
      (1, [1, 0]), (2, [1, 1, 0]), (9, [1, 1, 1, 1, 1, 1, 1, 1, 1, 0]), (10, [2, 3, 2, 3, 0]), (12, [3, 3, 3, 3, 0]),
      (13, [2, 3, 2, 3, 3, 0]),
    ]
    for (count, pages) in cases {
      let fragments = visitors(count).toProjectable().fragments
      XCTAssertEqual(visitors(count).pageCount, pages.count, "\(count)")
      XCTAssertEqual(Set(fragments.map { $0.id }).count, pages.count, "\(count)")
      XCTAssertEqual(fragments.map { $0.names.count }, pages, "\(count)")
      XCTAssertEqual(fragments.flatMap { $0.names }, visitors(count).names, "\(count)")
      XCTAssertEqual(Set(fragments.map { $0.text }), ["¡Bienvenidos!"], "\(count)")
    }
  }

  func test047CA12OnlyTheAutomaticPaceCarriesATime() {
    XCTAssertTrue(visitors(2).toProjectable().passesAlone)
    let manual = visitors(2).with(passesAlone: false)
    XCTAssertFalse(manual.toProjectable().passesAlone)
    XCTAssertFalse(manual.withNamesFrom("Eva").passesAlone)
  }

  func test047CA09TheGreetingTravelsToTheOutputs() throws {
    let content = visitors(19).toProjectable()
    let state = ProjectionState(liveContent: content, liveFragment: content.fragments.last)

    XCTAssertEqual(try ProjectionState(json: state.toJson()), state)
  }

  func test047OnlyNamesMakeAServiceWorthFinishing() {
    XCTAssertTrue(ServicePlan().isEmpty)
    XCTAssertFalse(ServicePlan(visitors: visitors(1)).isEmpty)
    XCTAssertTrue(ServicePlan(visitors: Visitors(message: "Hola")).isEmpty)
  }
}
