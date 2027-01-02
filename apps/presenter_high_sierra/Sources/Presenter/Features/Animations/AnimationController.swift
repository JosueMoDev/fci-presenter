import Foundation
import Core

public final class AnimationController {
  public let store = Store(false)
  private let settings: SettingsController

  public init(settings: SettingsController) {
    self.settings = settings
  }

  public var isOn: Bool { store.value }

  public var live: OccasionAnimation? { isOn ? settings.state.animation : nil }

  public func toggle() { store.set(!isOn) }

  public func turnOff() { if isOn { store.set(false) } }

  @discardableResult
  public func show(_ animation: OccasionAnimation) -> Deferred<Bool> {
    store.set(true)
    return settings.chooseAnimation(animation)
  }
}
