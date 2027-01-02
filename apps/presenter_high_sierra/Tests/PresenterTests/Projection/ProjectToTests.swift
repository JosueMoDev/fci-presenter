import AppKit
import Core
import XCTest

@testable import Presenter

private let main = Output(id: "main", name: "Salón", width: 1920, height: 1080)
private let band = Output(id: "band", name: "Músicos", width: 1920, height: 1080)
private let desk = Output(id: "desk", name: "Pastor", width: 1280, height: 720)
private let all = [main, band, desk]
private let plan = ServicePlan(sermon: Sermon(topic: "La fe", preacher: "Ana Ruiz"))
  .withReading(passageOfJohn("1"))
  .add(praise.toProjectable())
  .add(faithful.toProjectable())
  .add(sampleFile)
private let buttonLabel = "Proyectar en…"
private let back = "Volver a lo general"
private let faithfulFirst = "Primera frase\nCada día veo tu amor"

final class ProjectToTests: XCTestCase {
  private func openWith(projecting: [String] = ["main", "band", "desk"], at step: ServiceStep = .music) throws -> (ServiceApp, OperatorHarness) {
    let service = ServiceApp(plan: plan)
    let app = try service.open(self, window: NSSize(width: 1920, height: 1200))
    app.displays.connect(all)
    app.settle()
    for id in projecting { app.pressInCard(id, "Proyectar") }
    app.openStep(step)
    return (service, app)
  }

  private func song(_ app: OperatorHarness, _ index: Int) -> NSView? { app.planRow(.music, index) }

  private func ask(_ app: OperatorHarness, _ row: NSView?) { app.tap(app.inside(row, buttonLabel)) }

  private func target(_ app: OperatorHarness, _ id: String) -> NSView? { app.identifiedInSheet("target-\(id)") }

  private func isChosen(_ app: OperatorHarness, _ id: String) -> Bool {
    (target(app, id)?.accessibilityValue() as? Int) == 1
  }

  private func confirm(_ app: OperatorHarness) { app.tapInSheet(app.inSheet("Proyectar")) }

  private func send(_ app: OperatorHarness, _ index: Int, _ id: String) {
    ask(app, song(app, index))
    app.tapInSheet(target(app, id))
    confirm(app)
  }

  private func pressTooltip(_ app: OperatorHarness, _ id: String, _ label: String) { app.tap(app.inCard(id, label)) }

  private var hasDialog: (OperatorHarness) -> Bool = { $0.sheet?.accessibilityIdentifier() == "project-to" }

  private func allShow(_ text: String?) -> [String: String?] {
    Dictionary(uniqueKeysWithValues: all.map { ($0.id, text) })
  }

  func test029CA01ItNeedsTwoProjectingScreens() throws {
    let (_, app) = try openWith(projecting: ["main"])

    app.tapKey(Key.down, holding: .command)
    XCTAssertNil(app.view(labeled: buttonLabel))
    app.tapKey(Key.p, "p", holding: .command)
    XCTAssertFalse(hasDialog(app))
    app.pressInCard("band", "Proyectar")
    XCTAssertNotNil(app.inside(song(app, 0), buttonLabel))
    app.tapKey(Key.p, "p", holding: .command)
    XCTAssertFalse(hasDialog(app))
    app.tapKey(Key.down, holding: .command)
    app.tapKey(Key.p, "p", holding: .command)
    XCTAssertTrue(hasDialog(app))
    XCTAssertTrue(OperatorHarness.texts(in: app.sheet?.contentView).contains(praise.title))
  }

  func test029CA01EveryItemOfTheServiceHasTheButton() throws {
    let (_, app) = try openWith()

    for step in ServiceStep.allCases {
      app.openStep(step)
      XCTAssertNotNil(app.view(labeled: buttonLabel), "\(step)")
    }
    for section in [LibrarySection.songs, .bible] {
      app.openSection(section)
      XCTAssertNil(app.view(labeled: buttonLabel), "\(section)")
    }
  }

  func test029CA02ItStartsInAllAndListsTheProjectingOnes() throws {
    let (_, app) = try openWith(projecting: ["main", "band"])

    ask(app, song(app, 0))

    XCTAssertTrue(isChosen(app, "all"))
    XCTAssertEqual((target(app, "all") as? NSButton)?.title, "Todas las pantallas")
    XCTAssertEqual((target(app, "main") as? NSButton)?.title, "Salón")
    XCTAssertEqual((target(app, "band") as? NSButton)?.title, "Músicos")
    XCTAssertNil(target(app, "desk"))
  }

  func test029CA03LookingAtTheOptionsProjectsNothing() throws {
    let (service, app) = try openWith()
    let live = service.live
    ask(app, song(app, 0))

    for id in ["main", "band", "desk", "desk"] {
      app.tapKey(Key.down)
      XCTAssertTrue(isChosen(app, id), id)
    }
    app.tapKey(Key.up)
    XCTAssertTrue(isChosen(app, "band"))
    app.tapKey(Key.escape, "\u{1B}")

    XCTAssertFalse(hasDialog(app))
    XCTAssertEqual(service.live, live)
    app.expectShown(allShow(welcomeText))
  }

  func test029CA04CA13TheKeyboardSendsItToOneScreen() throws {
    let (service, app) = try openWith()
    let live = service.live

    app.tapKey(Key.down, holding: .command)
    app.tapKey(Key.p, "p", holding: .command)
    app.tapKey(Key.down)
    app.tapKey(Key.down)
    app.tapKey(Key.enter, "\r")

    XCTAssertFalse(hasDialog(app))
    XCTAssertEqual(service.live, live)
    app.expectShown(["main": welcomeText, "band": "Uno", "desk": welcomeText])
  }

  func test029CA04AVerseGoesToOneScreen() throws {
    let (service, app) = try openWith(at: .reading)
    let live = service.live

    app.tap(buttonLabel)
    app.tapInSheet(target(app, "desk"))
    confirm(app)

    XCTAssertEqual(service.live, live)
    app.expectShown(["main": welcomeText, "desk": "Juan 3, texto 1."])
  }

  func test029CA04TheRealWindowShowsOnlyItsOwnContent() throws {
    let (_, app) = try openWith()
    send(app, 0, "band")

    let windows = ["main", "band"].map { LiveOutputView(context: app.context, outputId: $0, isPreview: false) }
    windows.forEach { $0.render() }

    XCTAssertEqual(windows.map { $0.canvas.scene?.state.liveFragment?.text }, [welcomeText, "Uno"])
  }

  func test029CA04CA06TheOpenWindowsFollowEveryChange() throws {
    let service = ServiceApp(plan: plan)
    let app = try service.open(self, window: NSSize(width: 1920, height: 1200))
    let windows = ["main", "band"].map { LiveOutputView(context: app.context, outputId: $0, isPreview: false) }
    app.displays.connect(all)
    app.settle()
    let shown = { windows.map { $0.canvas.scene?.state.liveFragment?.text } }

    app.openStep(.music)
    XCTAssertNil(app.view(labeled: buttonLabel))
    for id in ["main", "band"] { app.pressInCard(id, "Proyectar") }
    XCTAssertNotNil(app.view(labeled: buttonLabel))
    send(app, 0, "band")
    XCTAssertEqual(shown(), [welcomeText, "Uno"])
    pressTooltip(app, "band", "Siguiente en Músicos")
    XCTAssertEqual(shown(), [welcomeText, "Dos"])
    app.projectRow(song(app, 1))
    XCTAssertEqual(shown(), [faithfulFirst, "Dos"])
    pressTooltip(app, "band", back)
    XCTAssertEqual(shown(), [faithfulFirst, faithfulFirst])
  }

  func test029CA05AllTheScreensLeavesNoneApart() throws {
    let (service, app) = try openWith()
    send(app, 0, "band")

    ask(app, song(app, 1))
    confirm(app)

    XCTAssertEqual(service.liveText, faithfulFirst)
    app.expectShown(allShow(faithfulFirst))
    XCTAssertNil(app.view(labeled: back))
  }

  func test029CA06TheUsualCommandsDoNotTouchIt() throws {
    let (service, app) = try openWith()
    send(app, 0, "band")
    let expectKept = { (general: String?) in app.expectShown(["main": general, "band": "Uno", "desk": general]) }

    app.projectRow(song(app, 1))
    expectKept(faithfulFirst)
    app.tapKey(Key.down)
    expectKept("Otra línea")
    app.tap(app.inside(song(app, 1), faithful.title))
    app.typeDigits("1")
    app.settle()
    expectKept(faithfulFirst)
    app.tapKey(Key.delete, "\u{7F}", holding: .option)
    XCTAssertEqual(service.live.mode, .textHidden)
    XCTAssertEqual(app.shownMode("band"), .normal)
    app.tapKey(Key.delete, "\u{7F}", holding: .command)
    expectKept(nil)
  }

  func test029CA07TheCardSaysWhatIsApartAndGivesItBack() throws {
    let (_, app) = try openWith()
    XCTAssertNil(app.view(labeled: back))

    send(app, 0, "band")

    XCTAssertTrue(app.cardHas("band", "Aparte: \(praise.title)"))
    XCTAssertFalse(OperatorHarness.texts(in: app.card("main")).contains { $0.contains("Aparte") })
    XCTAssertTrue(app.contains("En vivo: Bienvenida"))
    XCTAssertFalse(OperatorHarness.texts(in: song(app, 0)).contains("En vivo"))
    app.projectRow(song(app, 1))
    pressTooltip(app, "band", back)
    app.expectShown(["band": faithfulFirst])
    XCTAssertNil(app.view(labeled: back))
  }

  func test029CA08ItsLinesMoveOnlyInThatScreen() throws {
    let (service, app) = try openWith()
    let live = service.live
    send(app, 0, "band")

    for (label, text) in [
      ("Anterior en Músicos", "Uno"), ("Siguiente en Músicos", "Dos"), ("Siguiente en Músicos", "Dos"), ("Anterior en Músicos", "Uno"),
    ] {
      pressTooltip(app, "band", label)
      app.expectShown(["main": welcomeText, "band": text])
    }
    XCTAssertEqual(service.live, live)
  }

  func test029CA08ASingleLineHasNothingToMove() throws {
    let (_, app) = try openWith(at: .reading)
    app.tap(buttonLabel)
    app.tapInSheet(target(app, "band"))
    confirm(app)

    app.openStep(.welcome)
    app.tap(buttonLabel)
    app.tapInSheet(target(app, "desk"))
    confirm(app)

    XCTAssertNotNil(app.inCard("desk", back))
    XCTAssertNil(app.inCard("desk", "Siguiente en Pastor"))
  }

  func test029CA09TurningItOffGivesItBack() throws {
    let (_, app) = try openWith()
    send(app, 0, "band")

    app.pressInCard("band", "Dejar de proyectar")

    app.expectShown(allShow(welcomeText))
    app.pressInCard("band", "Proyectar")
    app.expectShown(["band": welcomeText])
  }

  func test029CA09AReconnectedScreenKeepsOnlyItsOwn() throws {
    let (_, app) = try openWith(projecting: ["main", "band"])
    send(app, 0, "band")

    app.displays.connect([main, desk])
    app.settle()
    app.pressInCard("desk", "Proyectar")

    app.expectShown(["main": welcomeText, "desk": welcomeText])
    app.displays.connect(all)
    app.settle()
    app.expectShown(["main": welcomeText, "band": "Uno", "desk": welcomeText])
  }

  func test029CA09AnotherScreenNeverInheritsIt() throws {
    let (_, app) = try openWith()
    send(app, 0, "band")

    app.displays.connect([main, desk])
    app.settle()
    app.displays.connect([main, desk, Output(id: "band", name: "Otra TV", width: 1920, height: 1080)])
    app.settle()

    app.expectShown(["band": welcomeText])
  }

  func test029CA10NothingApartIsKeptForTheNextTime() throws {
    let (service, first) = try openWith()
    send(first, 0, "band")
    first.settle(2)
    let kept = service.session.session?.projection.liveFragment?.text
    XCTAssertTrue(kept == nil || kept == welcomeText)
    first.close(self)

    let app = try service.open(self, window: NSSize(width: 1920, height: 1200))
    app.displays.connect(all)
    app.settle()
    app.pressInCard("band", "Proyectar")

    XCTAssertEqual(service.liveText, welcomeText)
    app.expectShown(allShow(welcomeText))
  }

  func test029CA11ALostScreenNeverSendsItToTheOthers() throws {
    let (service, app) = try openWith()
    let live = service.live
    ask(app, song(app, 0))
    app.tapInSheet(target(app, "band"))

    app.displays.connect([main, desk])
    app.settle()

    XCTAssertNil(target(app, "band"))
    XCTAssertTrue(isChosen(app, "all"))
    for _ in 0..<3 { app.tapKey(Key.enter, "\r") }
    XCTAssertTrue(hasDialog(app))
    XCTAssertEqual(service.live, live)
    app.expectShown(["main": welcomeText, "desk": welcomeText])
    app.tapInSheet(target(app, "all"))
    app.tapKey(Key.enter, "\r")
    XCTAssertFalse(hasDialog(app))
    XCTAssertEqual(service.liveText, "Uno")
  }

  func test029CA12TheUsualProyectarStillGoesToAll() throws {
    let (_, app) = try openWith()

    app.projectRow(song(app, 0))

    app.expectShown(allShow("Uno"))
    XCTAssertFalse(hasDialog(app))
  }

  func test029CA13TheReaderSaysWhichOptionIsChosen() throws {
    let (_, app) = try openWith()

    ask(app, song(app, 0))

    XCTAssertEqual(target(app, "all")?.accessibilityLabel(), "Todas las pantallas")
    XCTAssertEqual(target(app, "all")?.accessibilityValue() as? Int, 1)
    XCTAssertEqual(target(app, "band")?.accessibilityLabel(), "Músicos")
    XCTAssertEqual(target(app, "band")?.accessibilityValue() as? Int, 0)
  }

  func test029CA07GivingItBackIsInTheLineOfTheButtons() throws {
    let (_, app) = try openWith(projecting: ["main", "band"])
    app.displays.connect([main, band])
    app.settle()
    send(app, 0, "band")

    for size in [NSSize(width: 1920, height: 1200), NSSize(width: 1280, height: 800)] {
      app.resize(size)
      let backButton = try XCTUnwrap(app.view(labeled: back))
      let stop = try XCTUnwrap(app.inCard("band", "Dejar de proyectar"))
      let backCenter = backButton.convert(NSPoint(x: backButton.bounds.midX, y: backButton.bounds.midY), to: nil).y
      let stopCenter = stop.convert(NSPoint(x: stop.bounds.midX, y: stop.bounds.midY), to: nil).y
      XCTAssertEqual(backCenter, stopCenter, accuracy: 1, "\(size)")
    }
  }

  func test029TheCardsAndTheWindowFitAnySize() throws {
    let (_, app) = try openWith()
    send(app, 0, "band")
    app.assets.files["cielo.jpg"] = Data([1])
    _ = app.context.backgroundImage.use("cielo.jpg")
    app.settle()

    for size in [NSSize(width: 2560, height: 1440), NSSize(width: 1280, height: 800), NSSize(width: 1100, height: 800), NSSize(width: 800, height: 700)] {
      app.resize(size)
      ask(app, song(app, 0))
      XCTAssertTrue(hasDialog(app), "\(size)")
      app.tapKey(Key.escape, "\u{1B}")
    }
  }
}
