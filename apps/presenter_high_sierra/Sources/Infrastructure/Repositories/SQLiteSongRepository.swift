import Core
import Foundation

public final class SQLiteSongRepository: SongRepository {
  private static let batchSize = 100

  private let database: LibraryDatabase
  private lazy var index = LiveSongIndex { [weak self] in self?.all() ?? .value([]) }

  public init(_ database: LibraryDatabase) {
    self.database = database
  }

  public func search(_ query: String, _ listener: @escaping (Result<[SongMatch], Error>) -> Void) -> Subscription {
    index.watch { found in listener(found.map { $0.find(query) }) }
  }

  public func find(_ id: String) -> Deferred<Song?> {
    database.read { connection in
      let rows = try connection.query("SELECT * FROM song_rows WHERE id = ?", [.text(id)])
      return try SQLiteSongRepository.songsFrom(rows, connection).first
    }
  }

  public func all() -> Deferred<[Song]> {
    database.read { connection in
      try SQLiteSongRepository.songsFrom(try connection.query("SELECT * FROM song_rows"), connection)
    }
  }

  public func save(_ song: Song) -> Deferred<Void> {
    change { connection in
      try connection.upsert(
        .songs, keys: ["id": .text(song.id)], values: ["title": .text(song.title), "lyrics": .text(song.lyrics)])
      try connection.execute("DELETE FROM song_label_rows WHERE song_id = ?", [.text(song.id)])
      try SQLiteSongRepository.addDetails(song, connection)
    }
  }

  public func addAll(_ songs: [Song]) -> Deferred<Void> {
    change { connection in
      let known = Set(try connection.query("SELECT id FROM song_rows").map { $0.text("id") })
      var seen: Set<String> = []
      var added: [Song] = []
      for song in songs where !known.contains(song.id) {
        if seen.insert(song.id).inserted {
          added.append(song)
        } else if let place = added.firstIndex(where: { $0.id == song.id }) {
          added[place] = song
        }
      }
      for song in added {
        try connection.insert(
          .songs, ["id": .text(song.id), "title": .text(song.title), "lyrics": .text(song.lyrics)])
        try SQLiteSongRepository.addDetails(song, connection)
      }
    }
  }

  public func delete(_ id: String) -> Deferred<Void> {
    change { connection in
      try connection.execute("DELETE FROM song_rows WHERE id = ?", [.text(id)])
      try connection.removeFromService(ContentOrigin(module: Song.module, id: id))
    }
  }

  public func backgrounds() -> Deferred<[String: SongBackground]> {
    database.read { connection in
      var found: [String: SongBackground] = [:]
      for row in try connection.query("SELECT * FROM song_background_rows") {
        if let background = SongBackground.tryFromJson(JSON.parse(text: row.text("background"))) {
          found[row.text("song_id")] = background
        }
      }
      return found
    }
  }

  public func saveBackgrounds(_ backgrounds: [String: SongBackground?]) -> Deferred<Void> {
    database.write([.songBackgrounds]) { connection in
      for (id, background) in backgrounds {
        if let background = background {
          try connection.upsert(
            .songBackgrounds, keys: ["song_id": .text(id)], values: ["background": .text(background.toJson().text)])
        } else {
          try connection.execute("DELETE FROM song_background_rows WHERE song_id = ?", [.text(id)])
        }
      }
    }
  }

  private func change(_ write: @escaping (SQLiteConnection) throws -> Void) -> Deferred<Void> {
    database.write([.songs, .songLabels, .songBackgrounds, .serviceItems], write).then { [weak self] in
      self?.index.refreshIfUsed() ?? .value(())
    }
  }

  private static func songsFrom(_ rows: [SQLRow], _ connection: SQLiteConnection) throws -> [Song] {
    var bySong: [String: [SQLRow]] = [:]
    for label in try connection.query("SELECT * FROM song_label_rows ORDER BY position") {
      bySong[label.text("song_id"), default: []].append(label)
    }
    let names = { (songId: String, kind: String) in
      (bySong[songId] ?? []).filter { $0.text("kind") == kind }.map { $0.text("name") }
    }
    return rows.map { row in
      let id = row.text("id")
      return Song(
        id: id, title: row.text("title"), lyrics: row.text("lyrics"), artists: names(id, "artist"),
        genres: names(id, "genre"), topics: names(id, "topic"))
    }
  }

  private static func addDetails(_ song: Song, _ connection: SQLiteConnection) throws {
    for (kind, names) in [("artist", song.artists), ("genre", song.genres), ("topic", song.topics)] {
      for (position, name) in names.enumerated() {
        try connection.insert(
          .songLabels,
          ["song_id": .text(song.id), "kind": .text(kind), "position": .int(Int64(position)), "name": .text(name)])
      }
    }
  }
}
