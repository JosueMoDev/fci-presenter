public protocol LocationAccess: AnyObject {
  func choose() -> Deferred<AssetLocation?>

  func open(_ location: AssetLocation?) -> Deferred<AssetLocation?>

  func reveal(_ path: String) -> Deferred<Bool>
}
