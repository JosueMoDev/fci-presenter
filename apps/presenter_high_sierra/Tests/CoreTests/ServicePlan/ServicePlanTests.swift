import Core
import XCTest

private func content(_ module: String, _ id: String) -> ProjectableContent {
  ProjectableContent(origin: ContentOrigin(module: module, id: id), title: id, fragments: [Fragment(id: "line-1", text: "Texto")])
}

private let plan = [
  content("announcements", "a1"), content("songs", "s1"), content("bible", "v1"), content("songs", "s2"),
  content("announcements", "a2"), content("songs", "s3"),
].reduce(ServicePlan()) { $0.add($1) }

private func titles(_ plan: ServicePlan, _ section: ServiceSection) -> [String] { plan.itemsIn(section).map { $0.content.title } }

private let song = Song(id: "song", title: "Canta", lyrics: "Uno\n\nDos")
private let notice = Announcement(id: "n", title: "Retiro", text: "Pronto")
private let empty = ServicePlan()

private func passage(_ verses: String) -> ProjectableContent {
  ProjectableContent(origin: ContentOrigin(module: BibleChapter.module, id: "7/JHN.3.\(verses)"), title: "Juan 3:\(verses) · ABC", fragments: [])
}

private func ready(_ plan: ServicePlan) -> [ServiceStep] { ServiceStep.allCases.filter(plan.isReady) }

final class ServicePlanTests: XCTestCase {
  func testEveryContentGoesToItsOwnSection() {
    XCTAssertEqual(titles(plan, .reading), [])
    XCTAssertEqual(titles(plan, .music), ["s1", "s2", "s3"])
    XCTAssertEqual(titles(plan, .verses), ["v1"])
    XCTAssertEqual(titles(plan, .announcements), ["a1", "a2"])
  }

  func testMovingAndRemovingOnlyAffectTheirSection() {
    let moved = plan.move(.music, 2, 0)

    XCTAssertEqual(titles(moved, .music), ["s3", "s1", "s2"])
    XCTAssertEqual(titles(moved, .announcements), ["a1", "a2"])
    let removed = moved.removeAt(.music, 1)
    XCTAssertEqual(titles(removed, .music), ["s3", "s2"])
    XCTAssertEqual(removed.items.count, 5)
  }

  func testAnEditedContentKeepsItsPlaceADeletedOneLeaves() {
    let edited = content("songs", "s2").with(title: "Nuevo")

    XCTAssertEqual(titles(plan.refresh(edited), .music), ["s1", "Nuevo", "s3"])
    XCTAssertEqual(titles(plan.forget(edited.origin), .music), ["s1", "s3"])
  }
}

final class ServiceStepsTests: XCTestCase {
  func testCA08ANewServiceOnlyHasTheFixedStepsReady() {
    XCTAssertEqual(ready(empty), [.welcome, .announcements])
  }

  func testCA08EachStepIsReadyWithWhatItNeeds() {
    XCTAssertTrue(ready(empty.withReading(passage("16"))).contains(.reading))
    XCTAssertTrue(ready(empty.add(song.toProjectable())).contains(.music))
    for (topic, preacher, isReady) in [("La fe", "Ana", true), ("La fe", " ", false), ("", "Ana", false)] {
      XCTAssertEqual(empty.with(sermon: Sermon(topic: topic, preacher: preacher)).isReady(.sermon), isReady, "\(topic)|\(preacher)")
    }
    XCTAssertFalse(empty.add(passage("16")).isReady(.sermon))
  }

  func testCA09ThereIsOneReadingAndAnotherOneReplacesIt() {
    XCTAssertEqual(titles(empty.withReading(passage("1-5")).withReading(passage("16")), .reading), ["Juan 3:16 · ABC"])
  }

  func testCA09TheReadingNeverJoinsTheVersesOfTheSermon() {
    let plan = empty.withReading(passage("16")).add(passage("17"))

    XCTAssertEqual(titles(plan, .reading), ["Juan 3:16 · ABC"])
    XCTAssertEqual(titles(plan, .verses), ["Juan 3:17 · ABC"])
    XCTAssertEqual(plan.holderOf(passage("17"))?.title, "Juan 3:17 · ABC")
  }

  func testCA20TheSameSongOrAnnouncementIsNotAddedTwice() {
    let plan = [song, song].reduce(empty) { $0.add($1.toProjectable()) }

    XCTAssertEqual(plan.items.count, 1)
    XCTAssertEqual(plan.add(notice.toProjectable()).add(notice.toProjectable()).itemsIn(.announcements).count, 1)
  }

  func testCA04TheFixedTextsAloneAreNothingToFinish() {
    XCTAssertTrue(empty.isEmpty)
    XCTAssertTrue(empty.with(welcome: "Hola").isEmpty)
    XCTAssertFalse(empty.add(song.toProjectable()).isEmpty)
    XCTAssertFalse(empty.with(sermon: Sermon(topic: "La fe")).isEmpty)
  }

  func testCA06TheWelcomeStartsWrittenAndIsASingleFragment() {
    XCTAssertEqual(empty.welcome, "Bienvenidos a Fraternidad Cristiana")
    let content = welcomeContent("Bienvenidos\n\nPasen adelante")
    XCTAssertEqual(content.title, "Bienvenida")
    XCTAssertEqual(content.fragments.map { $0.text }, ["Bienvenidos\n\nPasen adelante"])
  }

  func testCA14TheSermonCardGoesAtTheBottomWithBothTexts() {
    let card = Sermon(topic: " La fe ", preacher: "Ana Ruiz").toProjectable()

    XCTAssertEqual(card.title, "Tarjeta de la predicación")
    XCTAssertEqual(card.fragments.count, 1)
    XCTAssertEqual(card.fragments.first?.text, "La fe")
    XCTAssertEqual(card.fragments.first?.attribution, "Ana Ruiz")
    XCTAssertEqual(card.fragments.first?.layout, .lowerCard)
  }
}
