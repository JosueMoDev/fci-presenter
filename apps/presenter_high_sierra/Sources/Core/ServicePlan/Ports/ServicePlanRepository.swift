public protocol ServicePlanRepository: AnyObject {
  func load() -> Deferred<ServicePlan>

  func finishedItems() -> Deferred<[ServiceItem]>

  func saveItems(_ items: [ServiceItem]) -> Deferred<Void>

  func saveWelcome(_ text: String) -> Deferred<Void>

  func saveSermon(_ sermon: Sermon) -> Deferred<Void>

  func saveVisitors(_ visitors: Visitors) -> Deferred<Void>

  func finish() -> Deferred<Void>

  func recover() -> Deferred<Void>
}
