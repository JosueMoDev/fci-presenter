import Core
import Infrastructure
import XCTest

private let praise = Song(
  id: "praise", title: "Canta mi alma", lyrics: "Con todo el corazón\n\nPara siempre cantaré", artists: ["Ana Ruiz", "Coro Central"],
  genres: ["Adoración"], topics: ["Gratitud"])
private let byArtist = Song(id: "artist", title: "Otra", lyrics: "Una letra", artists: ["Corazón Vivo"])
private let byTitle = Song(id: "title", title: "Corazón nuevo", lyrics: "Un texto")

private func edited(_ song: Song, id: String? = nil, lyrics: String? = nil, artists: [String]? = nil) -> Song {
  Song(
    id: id ?? song.id, title: song.title, lyrics: lyrics ?? song.lyrics, artists: artists ?? song.artists, genres: song.genres,
    topics: song.topics)
}

final class LibrarySongsTests: XCTestCase {
  private var storage = LibraryStorage.inMemory()

  override func setUpWithError() throws {
    storage = LibraryStorage.inMemory()
    for song in [praise, byArtist, byTitle] { try awaited(storage.songs.save(song)) }
  }

  override func tearDownWithError() throws { try awaited(storage.close()) }

  private func ids(_ query: String) throws -> [String] { try firstSearch(storage.songs, query).map { $0.song.id } }

  func testKeepsEveryDetailOfASong() throws {
    XCTAssertEqual(try awaited(storage.songs.find("praise")), praise)
    XCTAssertNil(try awaited(storage.songs.find("missing")))
  }

  func testListsEverySongByTitleWithoutASearch() throws {
    XCTAssertEqual(try ids(" "), ["praise", "title", "artist"])
  }

  func testOrdersTheResultsByTitleArtistAndLyrics() throws {
    XCTAssertEqual(try ids("corazon"), ["title", "artist", "praise"])
  }

  func testFindsByGenreTopicUnfinishedWordAndSplitPhrase() throws {
    for query in ["adoracion", "GRATITUD", "siemp", "el corazón, para siempre", "alma ruiz"] {
      XCTAssertEqual(try ids(query), ["praise"], query)
    }
  }

  func testSymbolsInTheSearchDoNotFail() throws {
    XCTAssertEqual(try ids("\"corazón* (nuevo) AND"), [])
    XCTAssertEqual(try ids("\"corazón* (nuevo)"), ["title"])
    XCTAssertEqual(try ids("¿?").count, 3)
  }

  func testPointsToTheLineOnlyWhenTheLyricsMatch() throws {
    let byLyrics = try firstSearch(storage.songs, "siempre")
    let byTitle = try firstSearch(storage.songs, "alma")

    XCTAssertEqual(byLyrics.map { $0.lineIndex }, [1])
    XCTAssertEqual(byTitle.map { $0.lineIndex }, [nil])
  }

  func testAnEditedSongReplacesThePreviousOneInTheSearch() throws {
    try awaited(storage.songs.save(edited(praise, lyrics: "Texto distinto", artists: ["Luz"])))

    XCTAssertEqual(try ids("siempre"), [])
    XCTAssertEqual(try ids("ruiz"), [])
    XCTAssertEqual(try ids("distinto luz"), ["praise"])
  }

  func testAnOpenSearchReceivesNewSongs() throws {
    let songs = storage.songs
    var saved = false

    let counts: [Int] = try values(2, from: { listener in
      songs.search("corazon") { result in
        listener((try? result.get().count) ?? -1)
        if !saved {
          saved = true
          songs.save(edited(byTitle, id: "new")).whenDone { _ in }
        }
      }
    })

    XCTAssertEqual(counts, [3, 4])
  }
}

final class LibraryStorageTests: XCTestCase {
  func testSavesEditsAndListsAnnouncements() throws {
    let storage = LibraryStorage.inMemory()
    defer { _ = try? awaited(storage.close()) }
    let retreat = Announcement(id: "retreat", title: "Retiro", text: "Uno\n\nDos")
    let welcome = Announcement(id: "w", title: "bienvenidos", text: "Hola")

    try awaited(storage.announcements.save(retreat))
    try awaited(storage.announcements.save(welcome))

    XCTAssertEqual(try first(storage.announcements.watchAll()), [welcome, retreat])
    let changed = Announcement(id: retreat.id, title: retreat.title, text: "Tres")
    try awaited(storage.announcements.save(changed))
    XCTAssertEqual(try awaited(storage.announcements.find("retreat")), changed)
  }

  func testTheLibraryIsStillThereAfterClosingTheApp() throws {
    let folder = temporaryFolder("library")
    defer { try? FileManager.default.removeItem(at: folder) }
    let path = folder.appendingPathComponent("new/library.sqlite").path
    let before = LibraryStorage.inFile(path)
    try awaited(before.songs.save(praise))
    try awaited(before.close())

    let after = LibraryStorage.inFile(path)
    defer { _ = try? awaited(after.close()) }

    XCTAssertEqual(try awaited(after.songs.find("praise")), praise)
    XCTAssertEqual(try firstSearch(after.songs, "siempre").map { $0.lineIndex }, [1])
  }
}
