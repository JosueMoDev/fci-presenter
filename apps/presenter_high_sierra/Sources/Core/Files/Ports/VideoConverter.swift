public protocol VideoConverter: AnyObject {
  func canConvert(_ file: String) -> Deferred<Bool>

  func convert(_ file: String, into: String) -> Deferred<Bool>

  func cancel() -> Deferred<Void>
}
