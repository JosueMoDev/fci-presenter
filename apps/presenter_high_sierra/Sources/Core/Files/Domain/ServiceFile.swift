public struct NamedImage: Hashable {
  public let name: String
  public let file: String

  public init(name: String, file: String) {
    self.name = name
    self.file = file
  }
}

public enum ServiceFile {
  public static let module = "files"

  public static func pdf(id: String, name: String, file: String, pageCount: Int) -> ProjectableContent {
    ProjectableContent(
      origin: ContentOrigin(module: module, id: id), title: name,
      fragments: pageCount < 1
        ? []
        : (1...pageCount).map { page in
          Fragment(id: "page-\(page)", text: "Página \(page)", picture: Picture(file: file, page: page))
        })
  }

  public static func images(id: String, images: [NamedImage]) -> ProjectableContent {
    let fragments = images.map { Fragment(id: $0.file, text: $0.name, picture: Picture(file: $0.file)) }
    return ProjectableContent(
      origin: ContentOrigin(module: module, id: id), title: titleOf(fragments), fragments: fragments)
  }

  public static func video(id: String, name: String, file: String) -> ProjectableContent {
    ProjectableContent(
      origin: ContentOrigin(module: module, id: id), title: name,
      fragments: [Fragment(id: file, text: name, video: file)])
  }

  public static func isVideo(_ content: ProjectableContent) -> Bool { content.fragments.first?.video != nil }

  public static func isGroup(_ content: ProjectableContent) -> Bool {
    content.origin.module == module && !isPdf(content) && content.fragments.count > 1
  }

  public static func isPdf(_ content: ProjectableContent) -> Bool { content.fragments.first?.picture?.page != nil }

  public static func namesIn<Contents: Sequence>(_ contents: Contents) -> Set<String>
  where Contents.Element == ProjectableContent {
    Set(contents.flatMap { $0.fragments.flatMap { [$0.picture?.file, $0.video].compactMap { $0 } } })
  }

  public static func moveImage(_ group: ProjectableContent, _ from: Int, _ to: Int) -> ProjectableContent {
    if to < 0 || to >= group.fragments.count { return group }
    var fragments = group.fragments
    let moved = fragments.remove(at: from)
    fragments.insert(moved, at: to)
    return withImages(group, fragments)
  }

  public static func withoutImage(_ group: ProjectableContent, _ index: Int) -> ProjectableContent {
    if group.fragments.count == 1 { return group }
    var fragments = group.fragments
    fragments.remove(at: index)
    return withImages(group, fragments)
  }

  private static func withImages(_ group: ProjectableContent, _ images: [Fragment]) -> ProjectableContent {
    group.with(title: titleOf(images), fragments: images)
  }

  private static func titleOf(_ images: [Fragment]) -> String {
    guard let first = images.first else { return "" }
    return images.count == 1 ? first.text : "\(first.text) y \(images.count - 1) más"
  }
}
