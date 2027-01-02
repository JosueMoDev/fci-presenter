import Core
import Infrastructure
import XCTest

private let song = Song(id: "song", title: "Canta", lyrics: "Uno\n\nDos")
private let welcome = Announcement(id: "w", title: "Bienvenidos", text: "Hola")
private let retreat = Announcement(id: "r", title: "Retiro", text: "Pronto")
private let songItem = ServiceItem.inItsSection(song.toProjectable())
private let welcomeItem = ServiceItem.inItsSection(welcome.toProjectable())

final class ServiceStorageTests: XCTestCase {
  private var storage = LibraryStorage.inMemory()

  override func setUpWithError() throws {
    storage = LibraryStorage.inMemory()
    try awaited(storage.songs.save(song))
    try awaited(storage.announcements.save(welcome))
    try awaited(storage.announcements.save(retreat))
    try awaited(storage.servicePlan.saveItems([welcomeItem, songItem]))
  }

  override func tearDownWithError() throws { try awaited(storage.close()) }

  private func serviceTitles() throws -> [String] { try awaited(storage.servicePlan.load()).items.map { $0.content.title } }

  private func announcementCount() throws -> Int { try first(storage.announcements.watchAll()).count }

  func testKeepsTheOrderOfTheServiceAndShowsEditedContents() throws {
    XCTAssertEqual(try serviceTitles(), ["Bienvenidos", "Canta"])
    try awaited(storage.servicePlan.saveItems([songItem, welcomeItem, songItem]))
    try awaited(storage.songs.save(Song(id: song.id, title: "Nuevo", lyrics: song.lyrics)))
    XCTAssertEqual(try serviceTitles(), ["Nuevo", "Bienvenidos", "Nuevo"])
  }

  func testFinishingClearsServiceAndAnnouncementsNeverSongs() throws {
    try awaited(storage.servicePlan.finish())

    let plan = try awaited(storage.servicePlan.load())
    XCTAssertTrue(plan.items.isEmpty)
    XCTAssertTrue(plan.canRecover)
    XCTAssertEqual(try announcementCount(), 0)
    XCTAssertEqual(try awaited(storage.songs.find("song")), song)
  }

  func testRecoversTheFinishedServiceBeforeTheNewItems() throws {
    try awaited(storage.servicePlan.finish())
    try awaited(storage.servicePlan.saveItems([songItem]))
    try awaited(storage.servicePlan.recover())

    XCTAssertEqual(try serviceTitles(), ["Bienvenidos", "Canta", "Canta"])
    XCTAssertEqual(try announcementCount(), 2)
    XCTAssertFalse(try awaited(storage.servicePlan.load()).canRecover)
  }

  func testFinishingAnEmptyServiceKeepsTheRecoverableOne() throws {
    try awaited(storage.servicePlan.finish())
    try awaited(storage.servicePlan.finish())
    try awaited(storage.servicePlan.recover())

    XCTAssertEqual(try serviceTitles(), ["Bienvenidos", "Canta"])
  }

  func testOnlyTheLastFinishedServiceCanBeRecovered() throws {
    try awaited(storage.servicePlan.finish())
    try awaited(storage.servicePlan.saveItems([songItem]))
    try awaited(storage.servicePlan.finish())
    try awaited(storage.servicePlan.recover())

    XCTAssertEqual(try serviceTitles(), ["Canta"])
    XCTAssertEqual(try announcementCount(), 0)
  }

  func testDeletingRemovesFromTheLibrarySearchAndService() throws {
    try awaited(storage.songs.delete("song"))
    try awaited(storage.announcements.delete("w"))

    XCTAssertNil(try awaited(storage.songs.find("song")))
    XCTAssertTrue(try firstSearch(storage.songs, "canta").isEmpty)
    XCTAssertEqual(try serviceTitles(), [])
    XCTAssertEqual(try announcementCount(), 1)
  }

  func testNothingIsRecoverableOnceItsContentsWereDeleted() throws {
    try awaited(storage.announcements.delete("w"))
    try awaited(storage.announcements.delete("r"))
    try awaited(storage.servicePlan.finish())
    try awaited(storage.songs.delete("song"))

    XCTAssertFalse(try awaited(storage.servicePlan.load()).canRecover)
  }

  func testCA12KeepsTheReferenceOfTheVersesWithoutTheirText() throws {
    let verse = ProjectableContent(origin: ContentOrigin(module: "bible", id: "7/JHN.3.16-18"), title: "Juan 3:16-18 · ABC", fragments: [])

    try awaited(storage.servicePlan.saveItems([ServiceItem.inItsSection(verse)]))
    try awaited(storage.servicePlan.finish())
    try awaited(storage.servicePlan.recover())

    XCTAssertEqual(try awaited(storage.servicePlan.load()).itemsIn(.verses).map { $0.content }, [verse])
  }

  func testCA11KeepsTheSettingsApartFromTheSession() throws {
    XCTAssertEqual(try awaited(storage.settings.load()), AppSettings())
    let settings = AppSettings(defaultVersionId: "7", theme: ProjectionTheme(tone: .cream))

    try awaited(storage.settings.save(settings))
    try awaited(storage.servicePlan.finish())

    XCTAssertEqual(try awaited(storage.settings.load()), settings)
    XCTAssertNil(try awaited(storage.session.load()))
  }

  private func reopenedWithSessionRow(_ id: Int, _ data: String) throws -> LibraryStorage {
    let file = LibraryFile("settings")
    addTeardownBlock { file.remove() }
    let created = LibraryStorage.inFile(file.path)
    _ = try awaited(created.session.load())
    try awaited(created.close())
    try RawLibrary.run(file.path, "INSERT INTO session_rows (id, data) VALUES (\(id), '\(data)')")
    let reopened = LibraryStorage.inFile(file.path)
    addTeardownBlock { _ = try? self.awaited(reopened.close()) }
    return reopened
  }

  func testCA04TheLastUsedVersionIsNotAChoice() throws {
    XCTAssertEqual(try awaited(reopenedWithSessionRow(2, "{\"versionId\":\"NTV\"}").settings.load()), AppSettings())
  }

  func testCA12DamagedSettingsAreReported() throws {
    XCTAssertThrowsError(try awaited(reopenedWithSessionRow(3, "[]").settings.load())) { XCTAssertTrue($0 is FormatError, "\($0)") }
  }

  func testKeepsTheLastSession() throws {
    XCTAssertNil(try awaited(storage.session.load()))
    let content = song.toProjectable()
    let session = Session(projection: ProjectionState(liveContent: content, liveFragment: content.fragments.last), background: "sunset")

    try awaited(storage.session.save(Session(projection: ProjectionState(), background: "night")))
    try awaited(storage.session.save(session))

    XCTAssertEqual(try awaited(storage.session.load()), session)
  }

  func testALibraryFromEachOldVersionKeepsItsData() throws {
    for (version, sql, itemCount) in [(1, OldSchemas.first, 0), (2, OldSchemas.second, 2), (3, OldSchemas.third, 2)] {
      let file = LibraryFile("library")
      defer { file.remove() }
      try RawLibrary.run(file.path, sql, version: version)
      let updated = LibraryStorage.inFile(file.path)
      defer { _ = try? awaited(updated.close()) }

      XCTAssertEqual(
        try firstSearch(updated.songs, "ana").map { $0.song }, [Song(id: "song", title: "Canta", lyrics: "Uno\n\nDos", artists: ["Ana"])],
        "\(version)")
      XCTAssertEqual(try first(updated.announcements.watchAll()), [welcome], "\(version)")
      XCTAssertEqual(try awaited(updated.servicePlan.load()).items.count, itemCount, "\(version)")
      try awaited(updated.servicePlan.saveItems([welcomeItem]))
      XCTAssertEqual(try awaited(updated.servicePlan.load()).items, [welcomeItem], "\(version)")
    }
  }
}
