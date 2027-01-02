import Foundation
import Core

public enum LibrarySection: Int, CaseIterable {
  case songs, bible, service, settings

  public var label: String {
    switch self {
    case .songs: return "Música"
    case .bible: return "Biblia"
    case .service: return "Mi servicio"
    case .settings: return "Ajustes"
    }
  }

  public var icon: AppIcon {
    switch self {
    case .songs: return .music
    case .bible: return .book
    case .service: return .checklist
    case .settings: return .sliders
    }
  }
}

public struct Workspace: Equatable {
  public let section: LibrarySection
  public let opened: [LibrarySection: ProjectableContent]

  public init(section: LibrarySection = .service, opened: [LibrarySection: ProjectableContent] = [:]) {
    self.section = section
    self.opened = opened
  }

  public var content: ProjectableContent? { opened[section] }
}

public final class WorkspaceController {
  public let store = Store(Workspace())

  public init() {}

  public var state: Workspace { store.value }

  public func show(_ section: LibrarySection) { store.set(Workspace(section: section, opened: state.opened)) }

  public func move(_ step: Int) {
    let sections = LibrarySection.allCases
    let count = sections.count
    show(sections[((state.section.rawValue + step) % count + count) % count])
  }

  public func open(_ content: ProjectableContent) {
    var opened: [LibrarySection: ProjectableContent] = [:]
    for (section, shown) in state.opened { opened[section] = shown.origin == content.origin ? content : shown }
    opened[state.section] = content
    keep(opened)
  }

  public func openChapter(_ chapter: ProjectableContent, from: LibrarySection, isRevealed: Bool) {
    let isSearching = from == .bible && !isRevealed && state.opened[.bible] == nil
    var opened = state.opened.filter { $0.value.origin.module != BibleChapter.module }
    if !isSearching { opened[.bible] = chapter }
    if isRevealed { opened[from] = chapter }
    keep(opened)
  }

  public func close() {
    var opened = state.opened
    opened[state.section] = nil
    keep(opened)
  }

  public func closeWhere(_ test: (ContentOrigin) -> Bool) { keep(state.opened.filter { !test($0.value.origin) }) }

  private func keep(_ opened: [LibrarySection: ProjectableContent]) {
    store.set(Workspace(section: state.section, opened: opened))
  }
}
