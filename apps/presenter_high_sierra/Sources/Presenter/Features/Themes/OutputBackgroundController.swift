import Core
import Foundation
import ImageIO

public final class OutputBackgroundController {
  public let store = Store(OutputBackgroundStyle.purple)

  public init() {}

  public var state: OutputBackgroundStyle { store.value }

  public func select(_ style: OutputBackgroundStyle) {
    if style != state { store.set(style) }
  }
}

public func liveSongIn(_ projection: ProjectionState) -> ContentOrigin? {
  guard let origin = projection.liveContent?.origin, origin.module == Song.module else { return nil }
  return origin
}

public enum OutputImages {
  public static let largest = CGSize(width: 3840, height: 2160)

  public static func decode(_ bytes: Data) -> CGImage? {
    guard let source = CGImageSourceCreateWithData(bytes as CFData, nil),
      let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
      let width = properties[kCGImagePropertyPixelWidth] as? CGFloat,
      let height = properties[kCGImagePropertyPixelHeight] as? CGFloat, width > 0, height > 0
    else { return nil }
    let scale = max(largest.width / width, largest.height / height)
    if scale >= 1 { return CGImageSourceCreateImageAtIndex(source, 0, nil) }
    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: ceil(max(width, height) * scale), kCGImageSourceShouldCacheImmediately: true,
    ]
    return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
  }

  public static func decodeLater(_ bytes: Data) -> Deferred<CGImage?> {
    Deferred.on(.global(qos: .userInitiated)) { decode(bytes) }
  }
}
