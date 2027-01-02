import Core
import Infrastructure
import XCTest

private let song = Song(id: "song", title: "Canta", lyrics: "Uno\n\nDos")
private let birthday = Announcement(id: "b", title: "Ana", text: "Felicidades")
private let sermon = Sermon(topic: "La fe", preacher: "Ana Ruiz")
private let reading = ProjectableContent(
  origin: ContentOrigin(module: "bible", id: "7/PSA.100.1-5"), title: "Salmos 100:1-5 · ABC", fragments: [])

final class ServiceItineraryStorageTests: XCTestCase {
  private var storage = LibraryStorage.inMemory()

  override func setUpWithError() throws {
    storage = LibraryStorage.inMemory()
    try awaited(storage.songs.save(song))
    try awaited(storage.announcements.save(birthday))
    try awaited(storage.servicePlan.saveWelcome("Hola a todos"))
    try awaited(storage.servicePlan.saveSermon(sermon))
    try awaited(
      storage.servicePlan.saveItems(ServicePlan().withReading(reading).add(song.toProjectable()).add(birthday.toProjectable()).items))
  }

  override func tearDownWithError() throws { try awaited(storage.close()) }

  private func load() throws -> ServicePlan { try awaited(storage.servicePlan.load()) }

  func testCA06ANewLibraryAlreadyHasTheWelcome() throws {
    XCTAssertEqual(try awaited(openLibrary().servicePlan.load()), ServicePlan())
  }

  func testCA03TheWholeItineraryComesBack() throws {
    let plan = try load()

    XCTAssertEqual(plan.welcome, "Hola a todos")
    XCTAssertEqual(plan.sermon, sermon)
    XCTAssertEqual(plan.itemsIn(.reading).map { $0.content }, [reading])
    XCTAssertEqual(plan.items.count, 3)
  }

  func testCA05FinishingKeepsTheWelcomeAndClearsTheRest() throws {
    try awaited(storage.servicePlan.finish())

    XCTAssertEqual(try load(), ServicePlan(welcome: "Hola a todos", canRecover: true))
    XCTAssertEqual(try first(storage.announcements.watchAll()), [])
  }

  func testCA05RecoveringBringsBackTheReadingAndTheSermon() throws {
    let before = try load()

    try awaited(storage.servicePlan.finish())
    try awaited(storage.servicePlan.saveWelcome("Otra bienvenida"))
    try awaited(storage.servicePlan.recover())

    XCTAssertEqual(try load(), before.with(welcome: "Otra bienvenida"))
    XCTAssertEqual(try first(storage.announcements.watchAll()), [birthday])
  }

  func testCA05RecoveringNeverLeavesTwoReadings() throws {
    try awaited(storage.servicePlan.finish())
    let other = reading.with(origin: ContentOrigin(module: "bible", id: "7/PSA.23.1"))
    try awaited(storage.servicePlan.saveItems(ServicePlan().withReading(other).items))

    try awaited(storage.servicePlan.recover())

    XCTAssertEqual(try load().itemsIn(.reading).map { $0.content }, [reading])
  }

  func testCA05AServiceWithOnlyTheSermonCanBeRecovered() throws {
    let only = openLibrary()

    try awaited(only.servicePlan.saveSermon(sermon))
    try awaited(only.servicePlan.finish())

    XCTAssertTrue(try awaited(only.servicePlan.load()).canRecover)
    try awaited(only.servicePlan.recover())
    XCTAssertEqual(try awaited(only.servicePlan.load()).sermon, sermon)
  }

  func test041CA07TheOldKindsAreKeptAsPlainAnnouncements() throws {
    let file = LibraryFile("library")
    addTeardownBlock { file.remove() }
    let before = LibraryStorage.inFile(file.path)
    try awaited(before.announcements.save(birthday))
    try awaited(before.servicePlan.saveItems(ServicePlan().add(birthday.toProjectable()).items))
    try awaited(before.close())
    try RawLibrary.run(file.path, "UPDATE announcement_rows SET kind = 'birthday', expires_on = '2020-01-01'")

    let updated = openLibrary(file.path)

    XCTAssertEqual(try awaited(updated.announcements.find("b")), birthday)
    XCTAssertEqual(try awaited(updated.servicePlan.load()).items.map { $0.content }, [birthday.toProjectable()])
  }

  func testCA12SongsAreFoundWithOrWithoutAccents() throws {
    try awaited(storage.songs.save(Song(id: "faith", title: "Tu fidelidad", lyrics: "Cada día veo tu amor", artists: ["José Peña"])))

    for query in ["FIDELIDAD", "jose pena", "josé", "cada dia veo"] {
      XCTAssertEqual(try firstSearch(storage.songs, query).map { $0.song.id }, ["faith"], query)
    }
  }

  func testCA26ALibraryFromVersion4KeepsItsData() throws {
    let updated = openLibrary(try oldLibrary("library", OldSchemas.fourth, version: 4).path)

    let plan = try awaited(updated.servicePlan.load())
    XCTAssertEqual(plan.welcome, "Pasen adelante")
    XCTAssertTrue(plan.canRecover)
    XCTAssertEqual(
      plan.items.map { "\($0.section) \($0.content.title)" }, ["music Canta", "verses Juan 3:16 · ABC", "announcements Retiro"])
    XCTAssertEqual(try first(updated.announcements.watchAll()), [Announcement(id: "r", title: "Retiro", text: "Pronto")])
    try awaited(updated.servicePlan.recover())
    let recovered = try awaited(updated.servicePlan.load())
    XCTAssertEqual(recovered.welcome, "Pasen adelante")
    XCTAssertEqual(recovered.itemsIn(.announcements).map { $0.content.title }, ["Antes", "Retiro"])
  }
}

final class SongImportStorageTests: XCTestCase {
  private let anthem = Song(
    id: "a1", title: "Cuán grande", lyrics: "Señor mi Dios\n\nMi corazón", artists: ["José", "Ana"], genres: ["Himno"],
    topics: ["Adoración"])

  func test044CA01CA09ImportedSongsAreWholeAndCanBeFound() throws {
    let songs = openLibrary().songs

    try awaited(songs.addAll([anthem]))

    XCTAssertEqual(try awaited(songs.all()), [anthem])
    XCTAssertEqual(try awaited(songs.find("a1")), anthem)
    for query in ["cuan", "jose", "adoracion", "corazon"] { XCTAssertEqual(try firstSearch(songs, query).map { $0.song }, [anthem], query) }
  }

  func test044CA04CA05ItNeverReplacesNorDeletes() throws {
    let songs = openLibrary().songs
    let mine = Song(id: "a1", title: "Mía", lyrics: "Cambiada aquí")
    let other = Song(id: "z", title: "Otra", lyrics: "Sigue aquí")
    let added = Song(id: "n", title: "Nueva", lyrics: "Recién llegada")
    try awaited(songs.save(mine))
    try awaited(songs.save(other))

    try awaited(songs.addAll([anthem, added, added]))

    XCTAssertEqual(Set(try awaited(songs.all())), [mine, other, added])
    XCTAssertEqual(try awaited(songs.all()).count, 3)
    XCTAssertEqual(try firstSearch(songs, "señor"), [])
  }

  func testASavedSongIsFoundByItsNewWordsOnly() throws {
    let songs = openLibrary().songs

    try awaited(songs.save(anthem))
    try awaited(songs.save(Song(id: anthem.id, title: anthem.title, lyrics: "Otra letra", artists: anthem.artists, genres: anthem.genres, topics: anthem.topics)))

    XCTAssertEqual(try firstSearch(songs, "corazon"), [])
    XCTAssertEqual(try firstSearch(songs, "letra").count, 1)
  }

  func test044CA08TwoThousandSongsComeInQuickly() throws {
    let file = LibraryFile("songs")
    addTeardownBlock { file.remove() }
    let library = openLibrary(file.path)
    let songs: [JSON] = (0..<2000).map { index in
      [
        "id": .string("s\(index)"), "title": .string("Canción número \(index)"),
        "lyrics": .string((0..<24).map { "Línea \($0) de la canción \(index) con más palabras" }.joined(separator: "\n")),
        "artists": [.string("Autor \(index % 90)")],
      ]
    }
    let bytes = JSON.object(["format": "fci-songs", "version": 1, "songs": .array(songs)]).data
    let started = Date()

    let read = SongImport.tryRead(bytes, library: [])
    let readTime = Date().timeIntervalSince(started)
    try awaited(library.songs.addAll(read?.newSongs ?? []), timeout: 60)
    let savedTime = Date().timeIntervalSince(started)
    let again = SongImport.tryRead(bytes, library: try awaited(library.songs.all(), timeout: 60))
    let repeatedTime = Date().timeIntervalSince(started)

    let times = "leer \(Int(readTime * 1000)) ms, guardar \(Int((savedTime - readTime) * 1000)) ms, repetir \(Int((repeatedTime - savedTime) * 1000)) ms"
    XCTAssertEqual(again?.newSongs, [], times)
    XCTAssertEqual(again?.knownCount, 2000, times)
    XCTAssertLessThan(repeatedTime, 20, times)
  }
}
