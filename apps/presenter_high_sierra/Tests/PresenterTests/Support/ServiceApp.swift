import AppKit
import Core
import XCTest

@testable import Presenter

let welcomeText = "Bienvenidos a Fraternidad Cristiana"
let praise = Song(id: "praise", title: "Grande es tu amor", lyrics: "Uno\n\nDos", artists: ["José Peña"])
let faithful = Song(id: "faithful", title: "Tu fidelidad", lyrics: "Primera frase\nCada día veo tu amor\n\nOtra línea", artists: ["Coro"])
let forever = Song(id: "forever", title: "Cantaré por siempre", lyrics: "Solo una")
let sampleFile = ServiceFile.pdf(id: "sample", name: "Informe.pdf", file: "servicio-informe.pdf", pageCount: 2)

func passageOfJohn(_ verses: String) -> ProjectableContent {
  ProjectableContent(
    origin: ContentOrigin(module: BibleChapter.module, id: "7/JHN.3.\(verses)"), title: "Juan 3:\(verses) · ABC", fragments: [])
}

struct DiskDown: Error {}

final class StoredService: ServicePlanRepository {
  var plan: ServicePlan
  private var finished: ServicePlan?
  var fails = false

  init(_ plan: ServicePlan = ServicePlan()) { self.plan = plan }

  func load() -> Deferred<ServicePlan> { checked { self.plan.with(canRecover: self.finished != nil) } }

  func finishedItems() -> Deferred<[ServiceItem]> { .value(finished?.items ?? []) }

  func saveItems(_ items: [ServiceItem]) -> Deferred<Void> { checked { self.plan = self.plan.with(items: items) } }

  func saveWelcome(_ text: String) -> Deferred<Void> { checked { self.plan = self.plan.with(welcome: text) } }

  func saveSermon(_ sermon: Sermon) -> Deferred<Void> { checked { self.plan = self.plan.with(sermon: sermon) } }

  func saveVisitors(_ visitors: Visitors) -> Deferred<Void> { checked { self.plan = self.plan.with(visitors: visitors) } }

  func finish() -> Deferred<Void> {
    checked {
      self.finished = self.plan
      self.plan = ServicePlan(welcome: self.plan.welcome, visitors: self.plan.visitors.with(names: []))
    }
  }

  func recover() -> Deferred<Void> {
    checked {
      self.plan = (self.finished ?? self.plan).with(welcome: self.plan.welcome)
      self.finished = nil
    }
  }

  private func checked<Value>(_ work: () -> Value) -> Deferred<Value> {
    fails ? .failure(DiskDown()) : .value(work())
  }
}

final class StoredSession: SessionStore {
  var session: Session?

  func load() -> Deferred<Session?> { .value(session) }

  func save(_ session: Session) -> Deferred<Void> {
    self.session = session
    return .value(())
  }
}

final class ServiceApp {
  static let serviceDay: Date = {
    var parts = DateComponents()
    (parts.year, parts.month, parts.day, parts.hour) = (2027, 1, 3, 9)
    return Calendar.current.date(from: parts) ?? Date()
  }()

  let service: StoredService
  let songs: [Song]
  let bible: FakeBible
  let assets: FakeAssetStore
  let session = StoredSession()
  let time: (() -> Date)?
  let alarm: Alarm?
  private(set) var harness: OperatorHarness?

  init(
    plan: ServicePlan = ServicePlan(), songs: [Song] = [praise, faithful, forever], assets: FakeAssetStore = FakeAssetStore(),
    time: (() -> Date)? = nil, alarm: Alarm? = nil, bible: FakeBible = FakeBible(settings: FakeBible.ready)
  ) {
    service = StoredService(plan)
    self.songs = songs
    self.assets = assets
    self.time = time
    self.alarm = alarm
    self.bible = bible
  }

  var app: OperatorHarness { harness! }

  var displays: FakeDisplayGateway { app.displays }

  var live: ProjectionState { app.projection }

  var liveText: String? { live.liveFragment?.text }

  @discardableResult
  func open(_ test: XCTestCase, window: NSSize = NSSize(width: 1440, height: 900)) throws -> OperatorHarness {
    let started = Date()
    let now = time ?? { ServiceApp.serviceDay.addingTimeInterval(Date().timeIntervalSince(started)) }
    let created = OperatorHarness(
      bible: bible, displays: FakeDisplayGateway([]), size: window, session: session, service: service, assets: assets, alarm: alarm,
      now: now)
    harness = created
    test.addTeardownBlock { created.close(test) }
    try created.open(test, songs: songs)
    return created
  }
}

extension OperatorHarness {
  func planRow(_ section: ServiceSection, _ index: Int) -> NSView? { identified("plan-\(section)-\(index)") }

  func inside(_ parent: NSView?, _ label: String) -> NSView? { OperatorHarness.view(labeled: label, in: parent) }

  func openStep(_ step: ServiceStep) { openServiceStep(step) }

  func write(_ identifier: String, _ text: String) { enterText(identified(identifier) as? AppTextField, text) }

  func projectRow(_ row: NSView?) { tap(inside(row, "Proyectar")) }

  func removeRow(_ row: NSView?) { tap(inside(row, "Quitar del servicio")) }
}
