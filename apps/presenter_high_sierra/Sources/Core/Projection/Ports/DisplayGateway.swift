public protocol DisplayGateway: AnyObject {
  var outputs: Feed<[Output]> { get }

  func open(_ outputId: String) -> Deferred<Bool>

  func close(_ outputId: String) -> Deferred<Bool>
}
