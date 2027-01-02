import Core
import Foundation

private let imagePrefix = "image:"

public final class SessionKeeper {
  private let context: AppContext
  private var subscriptions: [Subscription] = []
  private var lastLasting: ProjectionState?

  public init(context: AppContext) {
    self.context = context
  }

  public func keep() -> Deferred<Void> {
    restore().map { [weak self] _ in self?.listen() }
  }

  @discardableResult
  public func save() -> Deferred<Void> {
    let session = Session(
      projection: SessionKeeper.lasting(context.projection.state), background: backgroundName,
      backgroundGroup: context.backgroundGroup.state)
    return context.ports.session.save(session).recover { _ in () }
  }

  private static func lasting(_ projection: ProjectionState) -> ProjectionState {
    projection.liveContent?.origin == ServiceClock.origin ? ProjectionState() : projection
  }

  private var backgroundName: String {
    guard let image = context.backgroundImage.state else { return context.background.state.rawValue }
    return imagePrefix + image.name
  }

  private func listen() {
    lastLasting = SessionKeeper.lasting(context.projection.state)
    let save = { [weak self] in _ = self?.save() }
    subscriptions = [
      context.projection.store.observeChanges { [weak self] state in
        let lasting = SessionKeeper.lasting(state)
        guard lasting != self?.lastLasting else { return }
        self?.lastLasting = lasting
        save()
      },
      context.background.store.observeChanges { _ in save() },
      context.backgroundGroup.store.observeChanges { _ in save() },
      context.backgroundImage.store.observeChanges { _ in save() },
    ]
  }

  private func restore() -> Deferred<Void> {
    context.ports.session.load().map { [weak self] found in
      guard let self = self, let session = found else { return }
      if session.projection.liveFragment?.video == nil {
        self.context.projection.restore(session.projection)
        self.context.slideshow.hold()
      }
      if session.background.hasPrefix(imagePrefix) {
        let name = String(session.background.dropFirst(imagePrefix.count))
        if let group = session.backgroundGroup {
          self.context.backgroundGroup.restore(group, name)
        } else {
          self.context.backgroundImage.restore(name)
        }
      }
      if let style = OutputBackgroundStyle(rawValue: session.background) { self.context.background.select(style) }
    }.recover { _ in () }
  }
}
