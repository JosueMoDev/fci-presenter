import Foundation

public struct SongImport {
  public let newSongs: [Song]
  public let knownCount: Int
  public let unreadable: [UnreadableSong]

  public init(newSongs: [Song], knownCount: Int, unreadable: [UnreadableSong]) {
    self.newSongs = newSongs
    self.knownCount = knownCount
    self.unreadable = unreadable
  }

  public static func of(_ file: SongFile, library: [Song]) -> SongImport {
    var ids: Set<String> = []
    var byTitle: [String: [Song]] = [:]
    func isKnown(_ song: Song) -> Bool {
      ids.contains(song.id) || (byTitle[key(song.title)] ?? []).contains { key($0.lyrics) == key(song.lyrics) }
    }
    func remember(_ song: Song) {
      ids.insert(song.id)
      byTitle[key(song.title), default: []].append(song)
    }
    library.forEach(remember)
    var newSongs: [Song] = []
    for song in file.songs where !isKnown(song) {
      remember(song)
      newSongs.append(song)
    }
    return SongImport(
      newSongs: newSongs, knownCount: file.songs.count - newSongs.count, unreadable: file.unreadable)
  }

  public static func tryRead(_ bytes: Data, library: [Song]) -> SongImport? {
    SongFile.tryRead(bytes).map { of($0, library: library) }
  }

  private static func key(_ text: String) -> String { searchWords(text).joined(separator: " ") }
}
