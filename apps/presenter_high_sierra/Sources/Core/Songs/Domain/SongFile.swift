import Foundation

public enum SongFileProblem: String {
  case missingId, missingTitle, missingLyrics, invalid
}

public struct UnreadableSong: Hashable {
  public let name: String
  public let problem: SongFileProblem
}

public struct SongFile {
  public static let format = "fci-songs"
  public static let version = 1

  public let songs: [Song]
  public let unreadable: [UnreadableSong]

  public init(songs: [Song] = [], unreadable: [UnreadableSong] = []) {
    self.songs = songs
    self.unreadable = unreadable
  }

  public static func tryRead(_ bytes: Data) -> SongFile? {
    guard let json = JSON.parse(bytes), json["format"] == .string(format),
      json["version"] == .int(version), let entries = json["songs"]?.array
    else { return nil }
    var songs: [Song] = []
    var unreadable: [UnreadableSong] = []
    for (index, entry) in entries.enumerated() {
      switch songFrom(entry) {
      case .success(let song): songs.append(song)
      case .failure(let error):
        unreadable.append(UnreadableSong(name: nameOf(entry, index), problem: error.problem))
      }
    }
    return SongFile(songs: songs, unreadable: unreadable)
  }

  private static func songFrom(_ entry: JSON) -> Result<Song, SongFileError> {
    guard entry.object != nil, let artists = namesIn(entry["artists"]),
      let genres = namesIn(entry["genres"]), let topics = namesIn(entry["topics"])
    else { return .failure(SongFileError(.invalid)) }
    let id = textIn(entry["id"])
    if id.isEmpty { return .failure(SongFileError(.missingId)) }
    let title = textIn(entry["title"])
    if title.isEmpty { return .failure(SongFileError(.missingTitle)) }
    let lyrics = textIn(entry["lyrics"])
    if projectableLines(lyrics).isEmpty { return .failure(SongFileError(.missingLyrics)) }
    return .success(Song(id: id, title: title, lyrics: lyrics, artists: artists, genres: genres, topics: topics))
  }

  private static func nameOf(_ entry: JSON, _ index: Int) -> String {
    let title = entry.object != nil ? textIn(entry["title"]) : ""
    return title.isEmpty ? "Canción \(index + 1)" : title
  }

  private static func textIn(_ value: JSON?) -> String { value?.string?.trimmed() ?? "" }

  private static func namesIn(_ value: JSON?) -> [String]? {
    guard let value = value, !value.isNull else { return [] }
    guard let names = value.array, names.allSatisfy({ $0.string != nil }) else { return nil }
    return distinctNames(names.compactMap { $0.string })
  }
}

private struct SongFileError: Error {
  let problem: SongFileProblem

  init(_ problem: SongFileProblem) {
    self.problem = problem
  }
}
