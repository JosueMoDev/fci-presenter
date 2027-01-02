import CoreGraphics
import Core
import Foundation

public struct FileImport: Equatable {
  public let isBusy: Bool
  public let rejected: [RejectedFile]
  public let unplayable: [UnplayableVideo]
  public let converting: [UnplayableVideo]

  public init(isBusy: Bool = false, rejected: [RejectedFile] = [], unplayable: [UnplayableVideo] = [], converting: [UnplayableVideo] = []) {
    self.isBusy = isBusy
    self.rejected = rejected
    self.unplayable = unplayable
    self.converting = converting
  }

  public func with(
    isBusy: Bool? = nil, rejected: [RejectedFile]? = nil, unplayable: [UnplayableVideo]? = nil, converting: [UnplayableVideo]? = nil
  ) -> FileImport {
    FileImport(
      isBusy: isBusy ?? self.isBusy, rejected: rejected ?? self.rejected, unplayable: unplayable ?? self.unplayable,
      converting: converting ?? self.converting)
  }
}

public final class FileImportController {
  private static let testSize = CGSize(width: 64, height: 64)

  public let store = Store(FileImport())
  private let assets: AssetStore
  private let reader: PdfReader
  private let converter: VideoConverter?
  private let folder: AssetFolderController
  private let video: VideoController
  private let servicePlan: ServicePlanController
  private var isConverting = false
  private var isCancelled = false

  public init(
    assets: AssetStore, reader: PdfReader, converter: VideoConverter?, folder: AssetFolderController, video: VideoController,
    servicePlan: ServicePlanController
  ) {
    self.assets = assets
    self.reader = reader
    self.converter = converter
    self.folder = folder
    self.video = video
    self.servicePlan = servicePlan
  }

  public var state: FileImport { store.value }

  public func add(_ files: [URL]) {
    guard !files.isEmpty, !state.isBusy else { return }
    store.set(state.with(isBusy: true, rejected: []))
    let video = self.video
    let adding = AddFiles(
      store: assets, reader: reader, canOpenImage: FileImportController.canOpen,
      canOpenVideo: { [weak video] file in video?.canOpen(file) ?? .value(false) }, converter: converter)
    folder.ready.then { _ in adding(files.map { IncomingFile($0) }) }.onValue { [weak self] added in
      self?.finishAdding(added)
    }
  }

  public func dismiss() { store.set(state.with(rejected: [])) }

  public func discard(_ video: UnplayableVideo) {
    answer(video)
    _ = assets.delete(video.file)
  }

  public func convert(_ video: UnplayableVideo) {
    answer(video)
    store.set(state.with(converting: state.converting + [video]))
    guard !isConverting else { return }
    isConverting = true
    convertNext()
  }

  public func cancelConversion() {
    isCancelled = true
    _ = converter?.cancel()
  }

  private func finishAdding(_ added: AddedFiles) {
    let steps = added.contents.map { content in { [weak self] () -> Deferred<Void> in self?.servicePlan.add(content) ?? .value(()) } }
    Deferred.sequence(steps).onValue { [weak self] _ in
      guard let self = self else { return }
      self.store.set(self.state.with(isBusy: false, rejected: added.rejected, unplayable: self.state.unplayable + added.unplayable))
    }
  }

  private func answer(_ video: UnplayableVideo) {
    store.set(state.with(unplayable: state.unplayable.filter { $0 != video }))
  }

  private func convertNext() {
    guard let next = state.converting.first else {
      isConverting = false
      return
    }
    isCancelled = false
    let converted: Deferred<ProjectableContent?>
    if let converter = converter {
      let video = self.video
      converted = ConvertVideo(store: assets, converter: converter) { [weak video] file in video?.canOpen(file) ?? .value(false) }(next)
    } else {
      converted = .value(nil)
    }
    converted.then { [weak self] content -> Deferred<ProjectableContent?> in
      guard let self = self else { return .value(content) }
      if self.isCancelled {
        let names = ServiceFile.namesIn(content.map { [$0] } ?? [])
        return Deferred.all(names.map { self.assets.delete($0) }).map { _ in content }
      }
      guard let content = content else { return .value(nil) }
      return self.servicePlan.add(content).map { _ in content }
    }.onValue { [weak self] content in
      guard let self = self else { return }
      let failed = content == nil && !self.isCancelled
      self.store.set(
        self.state.with(
          rejected: self.state.rejected + (failed ? [RejectedFile(name: next.name, reason: .notConverted)] : []),
          converting: Array(self.state.converting.dropFirst())))
      self.convertNext()
    }
  }

  private static func canOpen(_ bytes: Data) -> Deferred<Bool> {
    Deferred.on(.global(qos: .userInitiated)) { PictureCodec.decode(bytes, within: testSize) != nil }
  }
}
