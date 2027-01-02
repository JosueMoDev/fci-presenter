import AVFoundation
import Core

public protocol Alarm: AnyObject {
  func ring()
  func silence()
}

public final class SoundAlarm: Alarm {
  private let sound: URL?
  private var player: AVAudioPlayer?

  public init(sound: URL?) {
    self.sound = sound
  }

  public func ring() {
    silence()
    guard let sound = sound, let player = try? AVAudioPlayer(contentsOf: sound) else { return }
    self.player = player
    player.play()
  }

  public func silence() {
    player?.stop()
    player = nil
  }
}

public struct ClockReading: Equatable {
  public let clock: ServiceClock
  public let seconds: Int
  public let isFinished: Bool
}

public func idleSecondsOf(_ kind: ClockKind, _ timerSeconds: Int) -> Int {
  switch kind {
  case .timer: return timerSeconds
  case .stopwatch: return 0
  }
}

public final class ServiceClockController {
  public let store: Store<ClockReading>
  private let settings: SettingsController
  private let projection: ProjectionController
  private let apart: ApartOutputsController
  private let alarm: Alarm?
  private let now: () -> Date
  private let tick = Later()

  public init(
    settings: SettingsController, projection: ProjectionController, apart: ApartOutputsController, alarm: Alarm?,
    now: @escaping () -> Date = Date.init
  ) {
    self.settings = settings
    self.projection = projection
    self.apart = apart
    self.alarm = alarm
    self.now = now
    let clock = ServiceClock()
    store = Store(ClockReading(clock: clock, seconds: clock.secondsAt(now()), isFinished: clock.isFinishedAt(now())))
  }

  public var state: ClockReading { store.value }

  public func content() -> ProjectableContent {
    let clock = state.clock
    return ServiceClock.contentOf(
      clock.kind, clock.isStarted ? clock.secondsAt(now()) : idleSecondsOf(clock.kind, settings.state.timerSeconds))
  }

  public func choose(_ kind: ClockKind) {
    guard !state.clock.isStarted else { return }
    store.set(readingOf(ServiceClock(kind: kind)))
  }

  public func start() {
    guard !state.clock.isStarted else { return }
    show(state.clock.start(now(), seconds: settings.state.timerSeconds))
  }

  public func toggle() {
    let clock = state.clock
    guard clock.isStarted, !state.isFinished else { return }
    show(clock.isRunning ? clock.pause(now()) : clock.resume(now()))
  }

  public func stop() {
    tick.cancel()
    alarm?.silence()
    store.set(readingOf(state.clock.stop()))
    if isClock(projection.state) { projection.clear() }
    for (id, one) in apart.state where isClock(one.projection) { apart.clear(id) }
  }

  public func toggleAlarm() {
    if settings.state.isAlarmOn { alarm?.silence() }
    settings.toggleAlarm()
  }

  private func show(_ clock: ServiceClock) {
    tick.cancel()
    let moment = now()
    let wasFinished = state.isFinished
    store.set(readingOf(clock))
    if clock.isRunning && !state.isFinished {
      tick.run(after: clock.untilNextSecond(moment)) { [weak self] in self?.show(clock) }
    }
    let content = ServiceClock.contentOf(clock.kind, state.seconds)
    if isClock(projection.state), let first = content.fragments.first { projection.replace(content, first.id) }
    apart.replace(content)
    if state.isFinished && !wasFinished && settings.state.isAlarmOn { alarm?.ring() }
  }

  private func readingOf(_ clock: ServiceClock) -> ClockReading {
    let moment = now()
    return ClockReading(clock: clock, seconds: clock.secondsAt(moment), isFinished: clock.isFinishedAt(moment))
  }

  private func isClock(_ state: ProjectionState) -> Bool { state.liveContent?.origin == ServiceClock.origin }
}
