import Core
import Foundation
import PDFKit

public final class PDFKitReader: PdfReader {
  private let queue = DispatchQueue(label: "org.fraternidadcristiana.presenter.pdf", qos: .userInitiated)

  public init() {}

  public func open(_ bytes: Data) -> Deferred<Result<PdfPages, FileFailure>> {
    Deferred.on(queue) { [queue] in
      guard let document = PDFDocument(data: bytes) else { return .failure(.damaged) }
      if document.isLocked && !document.unlock(withPassword: "") { return .failure(.needsPassword) }
      if document.pageCount == 0 { return .failure(.damaged) }
      return .success(PDFKitPages(document, queue))
    }
  }
}

private final class PDFKitPages: PdfPages {
  private let document: PDFDocument
  private let queue: DispatchQueue

  init(_ document: PDFDocument, _ queue: DispatchQueue) {
    self.document = document
    self.queue = queue
  }

  var count: Int { document.pageCount }

  func draw(_ page: Int, maxWidth: Int, maxHeight: Int) -> Deferred<PagePixels?> {
    Deferred.on(queue) { [document] in
      guard let source = document.page(at: page - 1) else { return nil }
      let bounds = source.bounds(for: .cropBox)
      let isTurned = source.rotation % 180 != 0
      let sourceWidth = isTurned ? bounds.height : bounds.width
      let sourceHeight = isTurned ? bounds.width : bounds.height
      guard sourceWidth > 0, sourceHeight > 0 else { return nil }
      let scale = min(CGFloat(maxWidth) / sourceWidth, CGFloat(maxHeight) / sourceHeight)
      let width = max(1, Int((sourceWidth * scale).rounded()))
      let height = max(1, Int((sourceHeight * scale).rounded()))
      return PDFKitPages.render(source, width: width, height: height, scale: scale)
    }
  }

  func close() -> Deferred<Void> { .value(()) }

  private static func render(_ page: PDFPage, width: Int, height: Int, scale: CGFloat) -> PagePixels? {
    let rowBytes = width * 4
    var pixels = Data(count: rowBytes * height)
    let drawn = pixels.withUnsafeMutableBytes { (buffer: UnsafeMutableRawBufferPointer) -> Bool in
      let info = CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
      guard
        let context = CGContext(
          data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: rowBytes,
          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info)
      else { return false }
      context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
      context.fill(CGRect(x: 0, y: 0, width: width, height: height))
      context.scaleBy(x: scale, y: scale)
      page.draw(with: .cropBox, to: context)
      return true
    }
    return drawn ? PagePixels(width: width, height: height, bgra: pixels) : nil
  }
}
