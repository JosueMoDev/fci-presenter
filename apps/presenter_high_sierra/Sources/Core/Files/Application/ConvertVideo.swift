public final class ConvertVideo {
  private static let resultExtension = "mov"

  private let store: AssetStore
  private let converter: VideoConverter
  private let canOpenVideo: (String) -> Deferred<Bool>

  public init(store: AssetStore, converter: VideoConverter, canOpenVideo: @escaping (String) -> Deferred<Bool>) {
    self.store = store
    self.converter = converter
    self.canOpenVideo = canOpenVideo
  }

  public func callAsFunction(_ video: UnplayableVideo) -> Deferred<ProjectableContent?> {
    let result = newServiceFileName(ConvertVideo.resultExtension)
    return isConverted(video.file, result).then { [store] isReady in
      store.delete(video.file).recover { _ in false }.then { _ -> Deferred<ProjectableContent?> in
        if isReady { return .value(ServiceFile.video(id: newId(), name: video.name, file: result)) }
        return store.delete(result).recover { _ in false }.map { _ in nil }
      }
    }
  }

  private func isConverted(_ file: String, _ result: String) -> Deferred<Bool> {
    converter.convert(file, into: result).then { [canOpenVideo] converted in
      converted ? canOpenVideo(result) : .value(false)
    }.recover { _ in false }
  }
}
