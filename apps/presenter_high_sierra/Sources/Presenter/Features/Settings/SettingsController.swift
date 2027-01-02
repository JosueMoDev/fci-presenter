import Foundation
import Core

public final class SettingsController {
  public let store = Store(AppSettings())
  private let settingsStore: SettingsStore
  public private(set) var ready: Deferred<Void> = .value(())

  public init(store settingsStore: SettingsStore) {
    self.settingsStore = settingsStore
    ready = settingsStore.load().map { [weak self] saved in
      guard let self = self, self.state == AppSettings() else { return }
      self.store.set(saved)
    }.recover { _ in () }
  }

  public var state: AppSettings { store.value }

  @discardableResult
  public func apply(_ settings: AppSettings) -> Deferred<Bool> {
    change(
      settings.with(
        outputTextSizes: state.outputTextSizes, outputImageShades: state.outputImageShades, timerMinutes: state.timerMinutes,
        exactTimer: .some(state.exactTimer), isAlarmOn: state.isAlarmOn, animation: state.animation))
  }

  @discardableResult
  public func resizeText(_ outputId: String, _ size: OutputTextSize) -> Deferred<Bool> {
    var sizes = state.outputTextSizes
    sizes[outputId] = size
    return change(state.with(outputTextSizes: sizes))
  }

  @discardableResult
  public func shadeImage(_ outputId: String, _ shade: ImageShade) -> Deferred<Bool> {
    var shades = state.outputImageShades
    shades[outputId] = shade
    return change(state.with(outputImageShades: shades))
  }

  @discardableResult
  public func chooseTimer(_ minutes: Int) -> Deferred<Bool> { change(state.with(timerMinutes: minutes, exactTimer: .some(nil))) }

  @discardableResult
  public func chooseExactTimer(_ seconds: Int) -> Deferred<Bool> { change(state.with(exactTimer: .some(seconds))) }

  @discardableResult
  public func toggleAlarm() -> Deferred<Bool> { change(state.with(isAlarmOn: !state.isAlarmOn)) }

  @discardableResult
  public func chooseAnimation(_ animation: OccasionAnimation) -> Deferred<Bool> { change(state.with(animation: animation)) }

  private func change(_ settings: AppSettings) -> Deferred<Bool> {
    store.set(settings)
    return settingsStore.save(settings).map { true }.recover { _ in false }
  }
}
