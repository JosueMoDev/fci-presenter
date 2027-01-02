import Core
import Foundation

public struct StartupState: Equatable {
  public var progress: Double = 0
  public var isFinished = false
  public var isOverdue = false

  public init() {}
}

public final class StartupController {
  private static let maxWait: TimeInterval = 180
  private static let sessionShare = 0.1
  private static let serviceShare = 0.1
  private static let biblesShare = 0.75

  public let store = Store(StartupState())
  private let context: AppContext
  private let keeper: SessionKeeper
  private let timer = Later()

  public init(context: AppContext, keeper: SessionKeeper) {
    self.context = context
    self.keeper = keeper
  }

  public var state: StartupState { store.value }

  public func start() {
    timer.run(after: StartupController.maxWait) { [weak self] in self?.store.update { $0.isOverdue = true } }
    Deferred.all([loadService(), loadBibles()]).onValue { [weak self] _ in
      self?.timer.cancel()
      self?.store.update {
        $0.progress = 1
        $0.isFinished = true
      }
    }
  }

  private func loadService() -> Deferred<Void> {
    Deferred.all([
      advanceAfter(keeper.keep(), StartupController.sessionShare),
      advanceAfter(context.servicePlan.ready, StartupController.serviceShare),
    ]).map { [weak self] _ in self?.context.startWithWelcome() }
  }

  private func loadBibles() -> Deferred<Void> {
    let source = context.bible.source
    let ready = context.bible.ready
    return source.versions().then { [weak self] result -> Deferred<Void> in
      guard let self = self, case .success(let versions) = result, !versions.isEmpty else { return .value(()) }
      let share = StartupController.biblesShare / Double(versions.count)
      return Deferred.all(versions.map { self.advanceAfter(source.books($0).ignoringValue(), share) }).ignoringValue()
    }.recover { _ in () }.then { _ in ready.recover { _ in () } }
  }

  private func advanceAfter(_ part: Deferred<Void>, _ share: Double) -> Deferred<Void> {
    part.recover { _ in () }.map { [weak self] _ in self?.store.update { $0.progress += share } }
  }
}

public final class CloseGuard {
  private let context: AppContext
  private let keeper: SessionKeeper
  private var isAsking = false

  public init(context: AppContext, keeper: SessionKeeper) {
    self.context = context
    self.keeper = keeper
  }

  public func confirmClose() -> Deferred<Bool> {
    guard !isAsking else { return .value(false) }
    let hasOutputs = !context.outputs.state.openIds.isEmpty
    let hasService = context.hasUnfinishedService
    guard hasOutputs || hasService, let prompts = context.prompts else { return .value(true) }
    isAsking = true
    let asked: Deferred<Bool> =
      hasService
      ? prompts.askToFinish(hasOutputs: hasOutputs).then { [weak self] choice in self?.closeAfter(choice) ?? .value(false) }
      : prompts.askConfirmation(
        icon: .power, title: "Cerrar la app",
        message: "Hay pantallas de proyección abiertas. Si cierras, dejan de mostrar el contenido.", confirmLabel: "Cerrar")
    return asked.map { [weak self] answer in
      self?.isAsking = false
      return answer
    }
  }

  private func closeAfter(_ choice: CloseChoice) -> Deferred<Bool> {
    switch choice {
    case .cancel: return .value(false)
    case .close: return .value(true)
    case .finishAndClose:
      return context.servicePlan.finish().then { [weak self] hasFinished -> Deferred<Bool> in
        guard hasFinished, let self = self else { return .value(hasFinished) }
        return self.keeper.save().map { true }
      }
    }
  }
}
