import Core
import Foundation

public final class LibraryQueries {
  private var stores: [LibrarySection: Store<String>] = [:]

  public init() {}

  public func store(_ section: LibrarySection) -> Store<String> {
    if let found = stores[section] { return found }
    let created = Store("")
    stores[section] = created
    return created
  }

  public func query(_ section: LibrarySection) -> String { store(section).value }

  public func search(_ section: LibrarySection, _ query: String) {
    let found = store(section)
    if query != found.value { found.set(query) }
  }
}
