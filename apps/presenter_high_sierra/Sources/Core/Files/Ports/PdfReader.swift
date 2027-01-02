import Foundation

public struct PagePixels {
  public let width: Int
  public let height: Int
  public let bgra: Data

  public init(width: Int, height: Int, bgra: Data) {
    self.width = width
    self.height = height
    self.bgra = bgra
  }
}

public protocol PdfReader: AnyObject {
  func open(_ bytes: Data) -> Deferred<Result<PdfPages, FileFailure>>
}

public protocol PdfPages: AnyObject {
  var count: Int { get }

  func draw(_ page: Int, maxWidth: Int, maxHeight: Int) -> Deferred<PagePixels?>

  func close() -> Deferred<Void>
}
