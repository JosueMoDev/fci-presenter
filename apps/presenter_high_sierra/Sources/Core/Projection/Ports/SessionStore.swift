public protocol SessionStore: AnyObject {
  func load() -> Deferred<Session?>

  func save(_ session: Session) -> Deferred<Void>
}
