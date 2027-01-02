import AppKit
import Core
import ImageIO

public final class PictureLoader {
  private static let maxOpenDocuments = 3

  private let read: (String) -> Deferred<Data?>
  private let reader: PdfReader
  private var documents: [(name: String, pages: PdfPages)] = []
  private var last: Deferred<Void> = .value(())

  public init(read: @escaping (String) -> Deferred<Data?>, reader: PdfReader) {
    self.read = read
    self.reader = reader
  }

  public func load(_ picture: Core.Picture, within: CGSize) -> Deferred<CGImage?> {
    inOrder { [weak self] in self?.loadNow(picture, within) ?? .value(nil) }
  }

  public func close() -> Deferred<Void> {
    inOrder { [weak self] in
      let open = self?.documents ?? []
      self?.documents = []
      return Deferred.sequence(open.map { document in { document.pages.close() } }).ignoringValue()
    }
  }

  private func inOrder<Value>(_ action: @escaping () -> Deferred<Value>) -> Deferred<Value> {
    let result = last.then { _ in action() }
    last = result.ignoringValue().recover { _ in () }
    return result
  }

  private func loadNow(_ picture: Core.Picture, _ within: CGSize) -> Deferred<CGImage?> {
    if let page = picture.page { return draw(picture.file, page, within) }
    return read(picture.file).then { bytes -> Deferred<CGImage?> in
      guard let bytes = bytes else { return .value(nil) }
      return Deferred.on(.global(qos: .userInitiated)) { PictureCodec.decode(bytes, within: within) }
    }
  }

  private func draw(_ file: String, _ page: Int, _ within: CGSize) -> Deferred<CGImage?> {
    documentNamed(file).then { pages -> Deferred<CGImage?> in
      guard let pages = pages else { return .value(nil) }
      return pages.draw(page, maxWidth: Int(within.width.rounded()), maxHeight: Int(within.height.rounded()))
        .map { pixels in pixels.flatMap(PictureCodec.image) }
    }
  }

  private func documentNamed(_ file: String) -> Deferred<PdfPages?> {
    if let index = documents.firstIndex(where: { $0.name == file }) {
      let open = documents.remove(at: index)
      documents.append(open)
      return .value(open.pages)
    }
    return read(file).then { [weak self, reader] bytes -> Deferred<PdfPages?> in
      guard let bytes = bytes else { return .value(nil) }
      return reader.open(bytes).then { opened -> Deferred<PdfPages?> in
        guard case .success(let pages) = opened, let self = self else { return .value(nil) }
        self.documents.append((file, pages))
        guard self.documents.count > PictureLoader.maxOpenDocuments else { return .value(pages) }
        return self.documents.removeFirst().pages.close().map { pages }
      }
    }
  }
}

public enum PictureCodec {
  public static func decode(_ bytes: Data, within: CGSize) -> CGImage? {
    guard let source = CGImageSourceCreateWithData(bytes as CFData, nil),
      let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
      let width = properties[kCGImagePropertyPixelWidth] as? CGFloat,
      let height = properties[kCGImagePropertyPixelHeight] as? CGFloat, width > 0, height > 0
    else { return nil }
    let scale = min(within.width / width, within.height / height)
    let longest = scale >= 1 ? max(width, height) : ceil(max(width * scale, height * scale))
    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: longest, kCGImageSourceShouldCacheImmediately: true,
    ]
    return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
  }

  public static func image(_ page: PagePixels) -> CGImage? {
    guard let provider = CGDataProvider(data: page.bgra as CFData) else { return nil }
    let info = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)
    return CGImage(
      width: page.width, height: page.height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: page.width * 4,
      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info, provider: provider, decode: nil, shouldInterpolate: true,
      intent: .defaultIntent)
  }
}

public final class PictureCache {
  private final class Request {
    var waiters: [() -> Bool] = []
    var isDone: Deferred<Bool>?
  }

  private let loadPicture: (Core.Picture) -> Deferred<CGImage?>
  private let capacity: Int
  private var images: [(picture: Core.Picture, image: CGImage)] = []
  private var requests: [Core.Picture: Request] = [:]
  private var last: Deferred<Void> = .value(())
  private var isDisposed = false

  public init(load: @escaping (Core.Picture) -> Deferred<CGImage?>, capacity: Int = 6) {
    loadPicture = load
    self.capacity = capacity
  }

  public func take(_ picture: Core.Picture) -> CGImage? {
    guard let index = images.firstIndex(where: { $0.picture == picture }) else { return nil }
    let found = images.remove(at: index)
    images.append(found)
    return found.image
  }

  public func load(_ picture: Core.Picture, isWanted: @escaping () -> Bool) -> Deferred<CGImage?> {
    if let ready = take(picture) { return .value(ready) }
    let request = requests[picture] ?? makeRequest(picture)
    request.waiters.append(isWanted)
    guard let isDone = request.isDone else { return .value(nil) }
    return isDone.then { [weak self] done -> Deferred<CGImage?> in
      guard isWanted(), let self = self else { return .value(nil) }
      return done ? .value(self.take(picture)) : self.load(picture, isWanted: isWanted)
    }
  }

  public func prepare(_ picture: Core.Picture, isWanted: @escaping () -> Bool) -> Deferred<Void> {
    load(picture, isWanted: isWanted).ignoringValue()
  }

  public func dispose() {
    isDisposed = true
    images.removeAll()
  }

  private func makeRequest(_ picture: Core.Picture) -> Request {
    let request = Request()
    let isDone = last.then { [weak self] _ -> Deferred<Bool> in self?.fetch(picture, request) ?? .value(true) }
    request.isDone = isDone
    last = isDone.ignoringValue().recover { _ in () }
    requests[picture] = request
    return request
  }

  private func fetch(_ picture: Core.Picture, _ request: Request) -> Deferred<Bool> {
    if !isDisposed && !request.waiters.contains(where: { $0() }) {
      requests[picture] = nil
      return .value(false)
    }
    let loading: Deferred<CGImage?> = isDisposed ? .value(nil) : loadPicture(picture).recover { _ in nil }
    return loading.map { [weak self] image in
      self?.requests[picture] = nil
      if let image = image { self?.keep(picture, image) }
      return true
    }
  }

  private func keep(_ picture: Core.Picture, _ image: CGImage) {
    guard !isDisposed else { return }
    images.append((picture, image))
    if images.count > capacity { images.removeFirst() }
  }
}
