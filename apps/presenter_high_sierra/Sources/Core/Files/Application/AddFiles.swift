import Foundation

private enum DocumentType: CaseIterable {
  case pdf, jpeg, png

  var fileExtension: String {
    switch self {
    case .pdf: return "pdf"
    case .jpeg: return "jpg"
    case .png: return "png"
    }
  }

  var signature: [UInt8] {
    switch self {
    case .pdf: return [0x25, 0x50, 0x44, 0x46, 0x2D]
    case .jpeg: return [0xFF, 0xD8, 0xFF]
    case .png: return [0x89, 0x50, 0x4E, 0x47]
    }
  }

  static func of(_ bytes: Data) -> DocumentType? {
    allCases.first { bytes.count >= $0.signature.count && Array(bytes.prefix($0.signature.count)) == $0.signature }
  }
}

private enum Saved {
  case pdf(String, pageCount: Int)
  case image(String)
  case video(String)
  case unplayable(String, canConvert: Bool)
}

private let digits = TextPattern(#"\d+"#)
private let digitWidth = 12

public final class AddFiles {
  private let store: AssetStore
  private let reader: PdfReader
  private let canOpenImage: (Data) -> Deferred<Bool>
  private let canOpenVideo: ((String) -> Deferred<Bool>)?
  private let converter: VideoConverter?

  public init(
    store: AssetStore, reader: PdfReader, canOpenImage: @escaping (Data) -> Deferred<Bool>,
    canOpenVideo: ((String) -> Deferred<Bool>)? = nil, converter: VideoConverter? = nil
  ) {
    self.store = store
    self.reader = reader
    self.canOpenImage = canOpenImage
    self.canOpenVideo = canOpenVideo
    self.converter = converter
  }

  public func callAsFunction(_ files: [IncomingFile]) -> Deferred<AddedFiles> {
    let steps = files.map { incoming in { self.save(incoming).map { (incoming, $0) } } }
    return Deferred.sequence(steps).map { results in
      var contents: [ProjectableContent] = []
      var images: [NamedImage] = []
      var rejected: [RejectedFile] = []
      var unplayable: [UnplayableVideo] = []
      for (incoming, result) in results {
        switch result {
        case .failure(let reason):
          rejected.append(RejectedFile(name: incoming.name, reason: reason))
        case .success(.pdf(let file, let pageCount)):
          contents.append(ServiceFile.pdf(id: newId(), name: incoming.name, file: file, pageCount: pageCount))
        case .success(.image(let file)):
          images.append(NamedImage(name: incoming.name, file: file))
        case .success(.video(let file)):
          contents.append(ServiceFile.video(id: newId(), name: incoming.name, file: file))
        case .success(.unplayable(let file, let canConvert)):
          unplayable.append(UnplayableVideo(name: incoming.name, file: file, canConvert: canConvert))
        }
      }
      if !images.isEmpty {
        let sorted = images.enumerated().sorted { one, other in
          let order = AddFiles.orderOf(one.element.name).compareCodeUnits(AddFiles.orderOf(other.element.name))
          return order != 0 ? order < 0 : one.offset < other.offset
        }.map { $0.element }
        contents.append(ServiceFile.images(id: newId(), images: sorted))
      }
      return AddedFiles(contents: contents, rejected: rejected, unplayable: unplayable)
    }
  }

  private func save(_ incoming: IncomingFile) -> Deferred<Result<Saved, FileFailure>> {
    guard let head = try? incoming.head() else { return .value(.failure(.unreadable)) }
    if let videoExtension = videoExtensionOf(head) { return saveVideo(incoming, videoExtension) }
    guard let type = DocumentType.of(head) else { return .value(.failure(.unsupported)) }
    guard let bytes = try? incoming.read() else { return .value(.failure(.unreadable)) }
    return saveDocument(bytes, type)
  }

  private func saveDocument(_ bytes: Data, _ type: DocumentType) -> Deferred<Result<Saved, FileFailure>> {
    let pages: Deferred<Result<Int, FileFailure>> =
      type == .pdf
      ? countPages(bytes)
      : canOpenImage(bytes).map { $0 ? .success(1) : .failure(.damaged) }.recover { _ in .failure(.damaged) }
    return pages.then { [store] counted -> Deferred<Result<Saved, FileFailure>> in
      switch counted {
      case .failure(let reason):
        return .value(.failure(reason))
      case .success(let pageCount):
        let file = newServiceFileName(type.fileExtension)
        return store.save(file, bytes).recover { _ in false }.map { saved in
          guard saved else { return .failure(.notSaved) }
          return .success(type == .pdf ? .pdf(file, pageCount: pageCount) : .image(file))
        }
      }
    }
  }

  private func saveVideo(_ incoming: IncomingFile, _ fileExtension: String) -> Deferred<Result<Saved, FileFailure>> {
    let file = newServiceFileName(fileExtension)
    return store.saveFile(file, from: incoming.source).recover { _ in false }.then { [self] saved in
      guard saved else { return .value(.failure(.notSaved)) }
      return canPlay(file).then { playable -> Deferred<Result<Saved, FileFailure>> in
        if playable { return .value(.success(.video(file))) }
        return self.canConvert(file).map { .success(.unplayable(file, canConvert: $0)) }
      }
    }
  }

  private func canPlay(_ file: String) -> Deferred<Bool> {
    (canOpenVideo?(file) ?? .value(false)).recover { _ in false }
  }

  private func canConvert(_ file: String) -> Deferred<Bool> {
    (converter?.canConvert(file) ?? .value(false)).recover { _ in false }
  }

  private func countPages(_ bytes: Data) -> Deferred<Result<Int, FileFailure>> {
    reader.open(bytes).then { opened -> Deferred<Result<Int, FileFailure>> in
      switch opened {
      case .failure(let reason):
        return .value(.failure(reason))
      case .success(let pdf):
        let count = pdf.count
        return pdf.close().map { count > 0 ? .success(count) : .failure(.damaged) }
      }
    }.recover { _ in .failure(.unreadable) }
  }

  private static func orderOf(_ name: String) -> String {
    digits.replacingAll(in: name.lowercased()) { match in
      let number = match[0] ?? ""
      return String(repeating: "0", count: max(0, digitWidth - number.length)) + number
    }
  }
}
