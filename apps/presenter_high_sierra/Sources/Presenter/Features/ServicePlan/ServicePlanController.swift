import Core
import Foundation

public struct ServicePlanState: Equatable {
  public var plan = ServicePlan()
  public var isLoaded = false
  public var hasFailed = false

  public init(plan: ServicePlan = ServicePlan(), isLoaded: Bool = false, hasFailed: Bool = false) {
    self.plan = plan
    self.isLoaded = isLoaded
    self.hasFailed = hasFailed
  }

  public var items: [ServiceItem] { plan.items }
}

public final class ServicePlanController {
  public let store = Store(ServicePlanState())
  private let repository: ServicePlanRepository
  private let assets: AssetStore
  public private(set) var ready: Deferred<Void> = .value(())
  public var onFinished: (() -> Void)?

  public init(repository: ServicePlanRepository, assets: AssetStore) {
    self.repository = repository
    self.assets = assets
    ready = reloadAfter { .value(()) }.ignoringValue()
  }

  public var state: ServicePlanState { store.value }

  @discardableResult
  public func add(_ content: ProjectableContent) -> Deferred<Void> { change { $0.add(content) } }

  @discardableResult
  public func removeAt(_ section: ServiceSection, _ index: Int) -> Deferred<Void> {
    forgettingFiles { self.change { $0.removeAt(section, index) } }
  }

  @discardableResult
  public func update(_ content: ProjectableContent) -> Deferred<Void> {
    forgettingFiles { self.change { $0.refresh(content) } }
  }

  @discardableResult
  public func move(_ section: ServiceSection, _ from: Int, _ to: Int) -> Deferred<Void> {
    change { $0.move(section, from, to) }
  }

  @discardableResult
  public func useAsReading(_ reading: ProjectableContent) -> Deferred<Void> { change { $0.withReading(reading) } }

  @discardableResult
  public func writeWelcome(_ text: String) -> Deferred<Void> {
    guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return .value(()) }
    return save(state.plan.with(welcome: text)) { [repository] in repository.saveWelcome(text) }
  }

  @discardableResult
  public func writeSermon(_ sermon: Sermon) -> Deferred<Void> {
    save(state.plan.with(sermon: sermon)) { [repository] in repository.saveSermon(sermon) }
  }

  @discardableResult
  public func writeVisitors(_ visitors: Visitors) -> Deferred<Void> {
    save(state.plan.with(visitors: visitors)) { [repository] in repository.saveVisitors(visitors) }
  }

  public func refresh(_ content: ProjectableContent) { show(state.plan.refresh(content)) }

  public func forget(_ origin: ContentOrigin) { show(state.plan.forget(origin)) }

  public func finish() -> Deferred<Bool> {
    finishedItems().then { [weak self] previous -> Deferred<Bool> in
      guard let self = self else { return .value(false) }
      return self.forgettingFiles(alsoIn: previous) { self.reloadAfter { self.repository.finish() } }
    }.map { [weak self] isFinished in
      if isFinished { self?.onFinished?() }
      return isFinished
    }
  }

  @discardableResult
  public func recover() -> Deferred<Void> { reloadAfter { self.repository.recover() }.ignoringValue() }

  private func finishedItems() -> Deferred<[ServiceItem]> { repository.finishedItems().recover { _ in [] } }

  private func forgettingFiles<Value>(alsoIn: [ServiceItem] = [], _ action: @escaping () -> Deferred<Value>)
    -> Deferred<Value>
  {
    let before = filesIn(state.items + alsoIn)
    return action().then { [weak self] result -> Deferred<Value> in
      guard let self = self, !before.isEmpty else { return .value(result) }
      return self.deleteUnused(before).map { result }
    }
  }

  private func deleteUnused(_ names: Set<String>) -> Deferred<Void> {
    repository.load().then { [repository] current in
      repository.finishedItems().map { finished in current.items + finished }
    }.then { [weak self, assets] kept -> Deferred<Void> in
      guard let self = self else { return .value(()) }
      let unused = names.subtracting(self.filesIn(kept)).sorted()
      return Deferred.sequence(unused.map { name in { assets.delete(name) } }).ignoringValue()
    }.recover { _ in () }
  }

  private func filesIn(_ items: [ServiceItem]) -> Set<String> { ServiceFile.namesIn(items.map { $0.content }) }

  private func change(_ edit: (ServicePlan) -> ServicePlan) -> Deferred<Void> {
    let plan = edit(state.plan)
    return save(plan) { [repository] in repository.saveItems(plan.items) }
  }

  private func save(_ plan: ServicePlan, _ write: @escaping () -> Deferred<Void>) -> Deferred<Void> {
    guard state.isLoaded else { return .value(()) }
    show(plan)
    return write().recover { [weak self] _ in self?.fail() }
  }

  private func reloadAfter(_ action: @escaping () -> Deferred<Void>) -> Deferred<Bool> {
    action().then { [repository] _ in repository.load() }.map { [weak self] plan in
      self?.store.set(ServicePlanState(plan: plan, isLoaded: true))
      return true
    }.recover { [weak self] _ in
      self?.fail()
      return false
    }
  }

  private func show(_ plan: ServicePlan) { store.set(ServicePlanState(plan: plan, isLoaded: state.isLoaded)) }

  private func fail() { store.set(ServicePlanState(plan: state.plan, isLoaded: state.isLoaded, hasFailed: true)) }
}

public final class ServiceStepController {
  public let store = Store(ServiceStep.allCases[0])

  public init() {}

  public var step: ServiceStep {
    get { store.value }
    set { if newValue != store.value { store.set(newValue) } }
  }

  public func move(_ distance: Int) {
    let all = ServiceStep.allCases
    guard let index = all.firstIndex(of: step) else { return }
    let next = index + distance
    guard next >= 0, next < all.count else { return }
    step = all[next]
  }
}

extension ServiceStep {
  public var number: Int { (ServiceStep.allCases.firstIndex(of: self) ?? 0) + 1 }

  public var label: String {
    switch self {
    case .welcome: return "Bienvenida"
    case .reading: return "Lectura inicial"
    case .music: return "Alabanza"
    case .sermon: return "Predicación"
    case .announcements: return "Anuncios"
    case .files: return "Archivos"
    }
  }

  public var help: String {
    switch self {
    case .welcome: return "Este anuncio sale solo al abrir la app. Puedes cambiar el mensaje."
    case .reading: return "Un versículo o un rango para leer al iniciar el culto. No se proyecta solo."
    case .music: return "Busca y elige las canciones de este servicio."
    case .sermon: return "El tema, quién predica, los puntos y los versículos."
    case .announcements: return "Los que siempre van y los que son solo de este culto."
    case .files: return "PDF, fotos y videos de este servicio. Agregarlos no los proyecta."
    }
  }
}

extension CardDesign {
  public var label: String {
    switch self {
    case .classic: return "Clásica"
    case .side: return "Lateral"
    case .corner: return "Esquina"
    case .right: return "Derecha"
    case .twoLines: return "Dos líneas"
    case .top: return "Arriba"
    }
  }
}

private let weekdays = ["domingo", "lunes", "martes", "miércoles", "jueves", "viernes", "sábado"]
private let months = [
  "enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre",
]

public func serviceTitle(_ day: Date) -> String {
  let parts = Calendar(identifier: .gregorian).dateComponents([.weekday, .day, .month], from: day)
  let weekday = weekdays[(parts.weekday ?? 1) - 1]
  return "Servicio del \(weekday) \(parts.day ?? 1) de \(months[(parts.month ?? 1) - 1])"
}

public func passageOf(_ origin: ContentOrigin) -> VerseId? {
  origin.module == BibleChapter.module ? VerseId.tryParse(origin.id) : nil
}

public func isLiveIn(_ state: ProjectionState, _ origin: ContentOrigin) -> Bool {
  guard let live = state.liveContent, let fragment = state.liveFragment else { return false }
  guard let passage = passageOf(origin) else { return live.origin == origin }
  guard let verse = BibleChapter.verseOf(fragment) else { return false }
  return live.origin.module == origin.module
    && live.origin.id.components(separatedBy: "/").last == "\(passage.bookId).\(passage.chapter)" && passage.covers(verse)
}

public func isRowLive(_ state: ProjectionState, _ content: ProjectableContent, _ fragment: Fragment?) -> Bool {
  isLiveIn(state, content.origin) && (fragment == nil || fragment?.id == state.liveFragment?.id)
}

public func isShownIn(_ state: ProjectionState, _ content: ProjectableContent, _ fragment: Fragment? = nil) -> Bool {
  isLiveIn(state, content.origin) && (fragment == nil || fragment == state.liveFragment)
    && (passageOf(content.origin) != nil || content.fragments.contains { $0 == state.liveFragment })
}
