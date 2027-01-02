import Core
import Infrastructure
import XCTest

private let points = [
  SermonPoint(id: "a", text: "Creer", marks: [TextMark(format: .highlight, start: 0, end: 5)], subpoints: [StyledText("Hebreos 11")]),
  SermonPoint(id: "b", text: "Esperar"),
]

extension XCTestCase {
  func openLibrary(_ path: String? = nil) -> LibraryStorage {
    let storage = path.map(LibraryStorage.inFile) ?? LibraryStorage.inMemory()
    addTeardownBlock { _ = try? self.awaited(storage.close()) }
    return storage
  }

  func oldLibrary(_ prefix: String, _ sql: String, version: Int) throws -> LibraryFile {
    let file = LibraryFile(prefix)
    addTeardownBlock { file.remove() }
    try RawLibrary.run(file.path, sql, version: version)
    return file
  }
}

final class SermonPointsStorageTests: XCTestCase {
  func test046CA08ThePointsGoWithTheServiceAndComeBack() throws {
    let service = openLibrary().servicePlan

    try awaited(service.saveSermon(Sermon(points: points)))
    XCTAssertEqual(try awaited(service.load()).sermon.points, points)
    try awaited(service.finish())
    let finished = try awaited(service.load())
    XCTAssertEqual(finished.sermon.points, [])
    XCTAssertTrue(finished.canRecover)
    try awaited(service.recover())
    XCTAssertEqual(try awaited(service.load()).sermon.points, points)
    try awaited(service.saveSermon(Sermon()))
    XCTAssertEqual(try awaited(service.load()).sermon, Sermon())
  }

  func test046CA08ALibraryFromVersion7KeepsItsSermon() throws {
    let file = try oldLibrary("points", OldSchemas.seventh, version: 7)
    let updated = LibraryStorage.inFile(file.path)
    let sermon = Sermon(topic: "La fe", preacher: "Ana Ruiz")

    XCTAssertEqual(try awaited(updated.servicePlan.load()).sermon, sermon)
    try awaited(updated.servicePlan.saveSermon(sermon.with(points: points)))
    try awaited(updated.close())

    let reopened = openLibrary(file.path)
    XCTAssertEqual(try awaited(reopened.servicePlan.load()).sermon.points, points)
    try awaited(reopened.servicePlan.recover())
    XCTAssertEqual(try awaited(reopened.servicePlan.load()).sermon.topic, "Antes")
  }

  func test046CA08DamagedPointsNeverStopTheService() throws {
    let file = LibraryFile("points")
    addTeardownBlock { file.remove() }
    let storage = LibraryStorage.inFile(file.path)
    try awaited(storage.servicePlan.saveSermon(Sermon(topic: "La fe", points: points)))
    try awaited(storage.close())
    try RawLibrary.run(file.path, "UPDATE sermon_rows SET points = '[{'")

    XCTAssertEqual(try awaited(openLibrary(file.path).servicePlan.load()).sermon, Sermon(topic: "La fe"))
  }

  func test053RF8TheDesignAndTheTitleGoWithTheService() throws {
    let service = openLibrary().servicePlan
    let sermon = Sermon(preacher: "Ana", title: .womanPastor, design: .side, pointsMode: .oneByOne)

    try awaited(service.saveSermon(sermon))
    XCTAssertEqual(try awaited(service.load()).sermon, sermon)
    try awaited(service.finish())
    XCTAssertEqual(try awaited(service.load()).sermon, Sermon())
    try awaited(service.recover())
    XCTAssertEqual(try awaited(service.load()).sermon, sermon)
  }

  func test053RF8OnlyADesignIsKeptWithoutAServiceToFinish() throws {
    let service = openLibrary().servicePlan
    let sermon = Sermon(design: .top)

    try awaited(service.saveSermon(sermon))
    try awaited(service.finish())

    let plan = try awaited(service.load())
    XCTAssertEqual(plan.sermon, sermon)
    XCTAssertFalse(plan.canRecover)
  }

  func test053RF2RF3ALibraryFromBeforeKeepsItsSermon() throws {
    let file = try oldLibrary(
      "points",
      OldSchemas.seventh + """
        ;
        ALTER TABLE sermon_rows ADD COLUMN "points" TEXT NOT NULL DEFAULT '[]';
        UPDATE sermon_rows SET preacher = 'Hna. Yami', points = '[{"id":"a","text":"Creer","detail":"Hebreos 11"}]' WHERE is_finished = 0
        """, version: 8)
    let updated = openLibrary(file.path)

    XCTAssertEqual(
      try awaited(updated.servicePlan.load()).sermon,
      Sermon(
        topic: "La fe", preacher: "Yami", title: .sister,
        points: [SermonPoint(id: "a", text: "Creer", subpoints: [StyledText("Hebreos 11")])]))
    try awaited(updated.servicePlan.recover())
    XCTAssertEqual(try awaited(updated.servicePlan.load()).sermon.fullPreacher, "Luis")
  }
}

private let report = ProjectableContent(
  origin: ContentOrigin(module: ServiceFile.module, id: "report"), title: "Informe.pdf",
  fragments: [
    Fragment(id: "page-1", text: "Página 1", picture: Picture(file: "servicio-1.pdf", page: 1)),
    Fragment(id: "page-2", text: "Página 2", picture: Picture(file: "servicio-1.pdf", page: 2)),
  ])
private let photo = ProjectableContent(
  origin: ContentOrigin(module: ServiceFile.module, id: "photo"), title: "foto.jpg",
  fragments: [Fragment(id: "servicio-2.jpg", text: "foto.jpg", picture: Picture(file: "servicio-2.jpg"))])

final class ServiceFilesStorageTests: XCTestCase {
  private func stored(_ storage: LibraryStorage) throws -> [ProjectableContent] {
    try awaited(storage.servicePlan.load()).items.map { $0.content }
  }

  func test033CA02LosArchivosSiguenEnSuOrdenAlReabrir() throws {
    let storage = openLibrary()

    try awaited(storage.servicePlan.saveItems([ServiceItem.inItsSection(photo), ServiceItem.inItsSection(report)]))

    XCTAssertEqual(try stored(storage), [photo, report])
    XCTAssertEqual(try awaited(storage.servicePlan.load()).itemsIn(.files).count, 2)
  }

  func test033UnServicioTerminadoConservaSusArchivos() throws {
    let storage = openLibrary()
    try awaited(storage.servicePlan.saveItems([ServiceItem.inItsSection(report)]))
    XCTAssertEqual(try awaited(storage.servicePlan.finishedItems()), [])

    try awaited(storage.servicePlan.finish())

    XCTAssertEqual(try awaited(storage.servicePlan.finishedItems()).map { $0.content }, [report])
    XCTAssertEqual(try stored(storage), [])
    try awaited(storage.servicePlan.recover())
    XCTAssertEqual(try stored(storage), [report])
  }

  func test033CA02UnaBaseAnteriorConservaElServicio() throws {
    let storage = openLibrary(try oldLibrary("files", OldSchemas.fifth, version: 5).path)

    let plan = try awaited(storage.servicePlan.load())
    XCTAssertEqual(plan.items.map { $0.content.title }, ["Juan 3:16 · ABC"])
    try awaited(storage.servicePlan.saveItems(plan.items + [ServiceItem.inItsSection(photo)]))
    XCTAssertEqual(try stored(storage).last, photo)
  }
}

private let group = ServiceFile.images(
  id: "g", images: [NamedImage(name: "a.jpg", file: "servicio-a.jpg"), NamedImage(name: "b.jpg", file: "servicio-b.jpg")])

final class SlideIntervalStorageTests: XCTestCase {
  func test036CA02ElTiempoDelGrupoSeConserva() throws {
    let storage = openLibrary()
    let slow = group.with(interval: .some(.ten))

    try awaited(storage.servicePlan.saveItems([ServiceItem.inItsSection(slow)]))
    XCTAssertEqual(try awaited(storage.servicePlan.load()).items.map { $0.content }, [slow])
    try awaited(storage.servicePlan.finish())
    try awaited(storage.servicePlan.recover())
    XCTAssertEqual(try awaited(storage.servicePlan.load()).items.map { $0.content }, [slow])
  }

  func test036CA02UnaBaseAnteriorConservaSusArchivos() throws {
    let storage = openLibrary(try oldLibrary("interval", OldSchemas.sixth, version: 6).path)

    XCTAssertEqual(try awaited(storage.servicePlan.load()).items.map { $0.content }, [group])
  }
}

final class SongBackgroundStorageTests: XCTestCase {
  private let song = Song(id: "a", title: "Gracias", lyrics: "Uno")
  private let other = Song(id: "b", title: "Otra", lyrics: "Dos")
  private let images = SongBackground.images(BackgroundGroup(images: ["a.jpg"], pace: .eachLine))
  private let motion = SongBackground.motion(
    MotionBackground(motion: .circle, tempo: Tempo(startedAt: Date(timeIntervalSince1970: 1_798_761_600), beatsPerMinute: 97.5)),
    behind: nil)

  func test050CA02CA09EachSongKeepsItsOwnAlsoWhenEdited() throws {
    let songs = openLibrary().songs
    try awaited(songs.save(song))
    try awaited(songs.save(other))
    XCTAssertEqual(try awaited(songs.backgrounds()), [:])

    try awaited(songs.saveBackgrounds(["a": images, "b": motion]))
    XCTAssertEqual(try awaited(songs.backgrounds()), ["a": images, "b": motion])
    try awaited(songs.save(Song(id: "a", title: "Gracias", lyrics: "Uno\n\nDos")))
    XCTAssertEqual(try awaited(songs.backgrounds())["a"], images)
    try awaited(songs.saveBackgrounds(["a": motion]))
    XCTAssertEqual(try awaited(songs.backgrounds()), ["a": motion, "b": motion])
    let removed: [String: SongBackground?] = ["a": nil]
    try awaited(songs.saveBackgrounds(removed))
    XCTAssertEqual(try awaited(songs.backgrounds()), ["b": motion])
    try awaited(songs.delete("b"))
    XCTAssertEqual(try awaited(songs.backgrounds()), [:])
  }

  func test050CA10ALibraryFromVersion9OpensWithNone() throws {
    let updated = openLibrary(try oldLibrary("backgrounds", OldSchemas.ninth, version: 9).path)

    XCTAssertEqual(try awaited(updated.songs.find("a")), song)
    XCTAssertEqual(try awaited(updated.songs.backgrounds()), [:])
    try awaited(updated.songs.saveBackgrounds(["a": images]))
    XCTAssertEqual(try awaited(updated.songs.backgrounds()), ["a": images])
  }
}

final class VisitorsStorageTests: XCTestCase {
  private let visitors = Visitors(message: "¡Qué alegría!", names: ["Ana", "Luis"])

  func test047CA08TheNamesLeaveComeBackAndTheMessageStays() throws {
    let service = openLibrary().servicePlan
    let stored = { try self.awaited(service.load()).visitors }

    XCTAssertEqual(try stored(), Visitors())
    try awaited(service.saveVisitors(visitors))
    XCTAssertEqual(try stored(), visitors)
    try awaited(service.finish())
    XCTAssertEqual(try stored(), visitors.with(names: []))
    XCTAssertTrue(try awaited(service.load()).canRecover)
    try awaited(service.saveVisitors(visitors.with(names: ["Luis", "Eva"])))
    try awaited(service.recover())
    XCTAssertEqual(try stored().names, ["Ana", "Luis", "Eva"])
    XCTAssertFalse(try awaited(service.load()).canRecover)
  }

  func test047CA12TheManualPaceStaysAfterFinishing() throws {
    let service = openLibrary().servicePlan

    try awaited(service.saveVisitors(visitors.with(passesAlone: false)))
    try awaited(service.finish())
    XCTAssertFalse(try awaited(service.load()).visitors.passesAlone)
    try awaited(service.saveVisitors(visitors))
    XCTAssertTrue(try awaited(service.load()).visitors.passesAlone)
  }

  func test047CA08TheNextFinishedServiceReplacesTheNames() throws {
    let service = openLibrary().servicePlan

    try awaited(service.saveVisitors(visitors))
    try awaited(service.finish())
    try awaited(service.saveSermon(Sermon(topic: "La fe")))
    try awaited(service.finish())
    try awaited(service.recover())

    XCTAssertEqual(try awaited(service.load()).visitors.names, [])
  }

  func test047CA08ALibraryFromVersion8KeepsItsService() throws {
    let updated = openLibrary(try oldLibrary("visitors", OldSchemas.eighth, version: 8).path)

    XCTAssertEqual(try awaited(updated.servicePlan.load()).sermon.topic, "La fe")
    try awaited(updated.servicePlan.saveVisitors(visitors))
    XCTAssertEqual(try awaited(updated.servicePlan.load()).visitors, visitors)
  }
}
