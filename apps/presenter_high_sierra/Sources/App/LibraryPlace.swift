import Foundation
import Infrastructure

enum LibraryPlace {
  private static let folder = "Library/Application Support"
  private static let ownName = "FCI Presenter High Sierra"
  private static let electronName = "FCI Presenter"
  private static let fileName = "library.sqlite"

  static var own: String { path(ownName) }

  static var electron: String { path(electronName) }

  private static func path(_ name: String) -> String { "\(NSHomeDirectory())/\(folder)/\(name)/\(fileName)" }

  static func prepare() -> LibraryCopyResult { LibraryCopy.copyIfNeeded(from: electron, to: own) }
}
