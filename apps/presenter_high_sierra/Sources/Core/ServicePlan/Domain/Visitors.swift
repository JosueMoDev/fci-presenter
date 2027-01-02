import Foundation

private let nameSeparators = TextPattern("[,;]")
private let spaces = TextPattern(#"\s+"#)

public struct Visitors: Hashable {
  public static let defaultMessage = "¡Bienvenidos!"
  public static let origin = ContentOrigin(module: "service", id: "visitors")
  public static let maxOneByOne = 9
  public static let maxNamesTogether = 3

  public let message: String
  public let names: [String]
  public let passesAlone: Bool

  public init(message: String = Visitors.defaultMessage, names: [String] = [], passesAlone: Bool = true) {
    self.message = message
    self.names = names
    self.passesAlone = passesAlone
  }

  public func with(message: String? = nil, names: [String]? = nil, passesAlone: Bool? = nil) -> Visitors {
    Visitors(message: message ?? self.message, names: names ?? self.names, passesAlone: passesAlone ?? self.passesAlone)
  }

  public var interval: SlideInterval? { passesAlone ? .three : nil }

  public var pageCount: Int { pages.count }

  public func withNamesFrom(_ written: String) -> Visitors {
    nameSeparators.replacingAll(in: written, with: "\n").components(separatedBy: "\n").flatMap(listedTextsIn)
      .reduce(self) { $0.adding($1) }
  }

  public func withName(_ index: Int, _ written: String) -> Visitors {
    let name = Visitors.tidy(written)
    var others = names
    others.remove(at: index)
    if name.isEmpty || Visitors.isIn(others, name) { return self }
    others.insert(name, at: index)
    return with(names: others)
  }

  public func withoutName(_ index: Int) -> Visitors {
    var others = names
    others.remove(at: index)
    return with(names: others)
  }

  public func toProjectable() -> ProjectableContent {
    ProjectableContent(
      origin: Visitors.origin, title: "Bienvenidas y listas",
      fragments: pages.enumerated().map { index, shown in
        Fragment(id: "visitors-\(index)", text: message.trimmed(), layout: .visitors, names: shown)
      },
      interval: interval)
  }

  private var pages: [[String]] { names.isEmpty ? [] : sharedOut + [[]] }

  private var sharedOut: [[String]] {
    let most = names.count > Visitors.maxOneByOne ? Visitors.maxNamesTogether : 1
    let count = Int((Double(names.count) / Double(most)).rounded(.up))
    return (0..<count).map { page in
      Array(names[(names.count * page / count)..<(names.count * (page + 1) / count)])
    }
  }

  private func adding(_ written: String) -> Visitors {
    let name = Visitors.tidy(written)
    return name.isEmpty || Visitors.isIn(names, name) ? self : with(names: names + [name])
  }

  private static func tidy(_ name: String) -> String { spaces.replacingAll(in: name.trimmed(), with: " ") }

  private static func isIn(_ names: [String], _ name: String) -> Bool {
    names.contains { $0.lowercased() == name.lowercased() }
  }
}
