import Core
import XCTest

final class AddFilesTests: XCTestCase {
  private var store = FakeAssetStore()
  private var reader = FakePdfReader()
  private var canOpenImages = true
  private var folder = IncomingFolder()
  private var addFiles: AddFiles!

  override func setUp() {
    store = FakeAssetStore()
    reader = FakePdfReader()
    canOpenImages = true
    folder = IncomingFolder()
    addFiles = AddFiles(store: store, reader: reader, canOpenImage: { [unowned self] _ in .value(self.canOpenImages) })
  }

  override func tearDown() { folder.remove() }

  private func pdf(_ name: String) -> IncomingFile { folder.file(name, Array("%PDF-1.7".utf8)) }
  private func jpg(_ name: String) -> IncomingFile { folder.file(name, [0xFF, 0xD8, 0xFF, 0xE0]) }
  private func png(_ name: String) -> IncomingFile { folder.file(name, [0x89, 0x50, 0x4E, 0x47]) }
  private func add(_ files: [IncomingFile]) throws -> AddedFiles { try awaited(addFiles(files)) }

  func test033CA01UnPdfSeAgregaConTodasSusPaginas() throws {
    let added = try add([pdf("Informe.pdf")])

    let content = try XCTUnwrap(added.contents.first)
    XCTAssertEqual(added.contents.count, 1)
    XCTAssertTrue(added.rejected.isEmpty)
    XCTAssertEqual(content.origin.module, ServiceFile.module)
    XCTAssertEqual(content.title, "Informe.pdf")
    XCTAssertEqual(content.fragments.count, 12)
    XCTAssertEqual(content.fragments.last?.text, "Página 12")
    XCTAssertEqual(content.fragments.last?.picture?.page, 12)
    XCTAssertTrue(ServiceFile.isPdf(content))
    let file = content.fragments.first?.picture?.file ?? ""
    XCTAssertTrue(isServiceFileName(file))
    XCTAssertTrue(file.hasSuffix(".pdf"))
    XCTAssertEqual(store.savedNames, [file])
  }

  func test033CA01UnaImagenEsUnArchivoDeUnaSolaPagina() throws {
    let content = try XCTUnwrap(try add([jpg("Foto.JPG")]).contents.first)

    XCTAssertEqual(content.title, "Foto.JPG")
    XCTAssertEqual(content.fragments.count, 1)
    XCTAssertNil(content.fragments.first?.picture?.page)
    XCTAssertEqual(content.fragments.first?.picture?.file.hasSuffix(".jpg"), true)
    XCTAssertFalse(ServiceFile.isPdf(content))
  }

  func test033CA01VariasImagenesFormanUnGrupoOrdenadoPorNombre() throws {
    let added = try add([png("foto 10.png"), jpg("Foto 2.jpg"), pdf("Informe.pdf"), jpg("foto 1.jpg")])

    XCTAssertEqual(added.contents.count, 2)
    let group = try XCTUnwrap(added.contents.first { !ServiceFile.isPdf($0) })
    XCTAssertEqual(group.fragments.map { $0.text }, ["foto 1.jpg", "Foto 2.jpg", "foto 10.png"])
    XCTAssertEqual(group.title, "foto 1.jpg y 2 más")
  }

  func test033CA07DicePorQueNoSeAgregaCadaArchivo() throws {
    canOpenImages = false

    let added = try add([jpg("rota.jpg"), folder.file("nota.pdf", Array("hola".utf8)), folder.folder("carpeta")])

    XCTAssertTrue(added.contents.isEmpty)
    XCTAssertEqual(
      added.rejected,
      [
        RejectedFile(name: "rota.jpg", reason: .damaged), RejectedFile(name: "nota.pdf", reason: .unsupported),
        RejectedFile(name: "carpeta", reason: .unreadable),
      ])
    XCTAssertTrue(store.savedNames.isEmpty)
  }

  func test033CA07UnPdfConContrasenaOSinPaginasNoSeAgrega() throws {
    reader.answer = .failure(.needsPassword)
    XCTAssertEqual(try add([pdf("clave.pdf")]).rejected.map { $0.reason }, [.needsPassword])
    let empty = FakePdf(0)
    reader.answer = .success(empty)

    XCTAssertEqual(try add([pdf("vacio.pdf")]).rejected.map { $0.reason }, [.damaged])
    XCTAssertTrue(empty.isClosed)
  }

  func test033CA07SiNoSePuedeGuardarNoSeAgrega() throws {
    store.canSave = false

    let added = try add([pdf("a.pdf"), jpg("b.jpg")])

    XCTAssertTrue(added.contents.isEmpty)
    XCTAssertEqual(added.rejected.map { $0.reason }, [.notSaved, .notSaved])
  }

  func test033SeOrdenanYSeQuitanLasImagenesDeUnGrupo() throws {
    let group = try XCTUnwrap(try add([jpg("a.jpg"), jpg("b.jpg"), jpg("c.jpg")]).contents.first)

    let moved = ServiceFile.moveImage(group, 0, 1)

    XCTAssertEqual(moved.fragments.map { $0.text }, ["b.jpg", "a.jpg", "c.jpg"])
    XCTAssertEqual(moved.title, "b.jpg y 2 más")
    XCTAssertEqual(moved.origin, group.origin)
    XCTAssertEqual(ServiceFile.moveImage(group, 0, -1), group)
    XCTAssertEqual(ServiceFile.moveImage(group, 2, 3), group)
    let less = ServiceFile.withoutImage(moved, 0)
    XCTAssertEqual(less.title, "a.jpg y 1 más")
    let one = ServiceFile.withoutImage(less, 1)
    XCTAssertEqual(one.title, "a.jpg")
    XCTAssertEqual(ServiceFile.withoutImage(one, 0), one)
  }

  func test033LosArchivosVanAlFinalDeMiServicio() throws {
    let file = try XCTUnwrap(try add([pdf("a.pdf")]).contents.first)

    let plan = ServicePlan().add(file)

    XCTAssertEqual(plan.itemsIn(.files).map { $0.content }, [file])
    XCTAssertEqual(ServiceStep.allCases.last, .files)
    XCTAssertFalse(ServicePlan().isReady(.files))
    XCTAssertTrue(plan.isReady(.files))
    XCTAssertEqual(ServiceFile.namesIn([file]), Set([file.fragments.first?.picture?.file].compactMap { $0 }))
  }

  func test033CA09LoQueEstaEnVivoSeRecuperaConSuPagina() throws {
    let file = try XCTUnwrap(try add([pdf("a.pdf")]).contents.first)

    let live = applyCommand(ProjectionState(), .project(content: file, fragmentId: file.fragments[4].id))

    XCTAssertEqual(try ProjectionState(json: live.toJson()), live)
  }
}

final class AddVideoTests: XCTestCase {
  private var store = FakeAssetStore()
  private var converter = FakeVideoConverter()
  private var canOpenVideos = true
  private var folder = IncomingFolder()
  private var addFiles: AddFiles!

  override func setUp() {
    store = FakeAssetStore()
    converter = FakeVideoConverter()
    canOpenVideos = true
    folder = IncomingFolder()
    addFiles = AddFiles(
      store: store, reader: FakePdfReader(), canOpenImage: { _ in .value(true) },
      canOpenVideo: { [unowned self] _ in .value(self.canOpenVideos) }, converter: converter)
  }

  override func tearDown() { folder.remove() }

  private func movie(_ name: String, _ brand: String) -> IncomingFile {
    folder.file(name, [0, 0, 0, 20] + Array("ftyp\(brand)".utf8) + [UInt8](repeating: 0, count: 5))
  }

  private func add(_ files: [IncomingFile]) throws -> AddedFiles { try awaited(addFiles(files)) }

  private func convert(_ video: UnplayableVideo) throws -> ProjectableContent? {
    try awaited(ConvertVideo(store: store, converter: converter, canOpenVideo: { [unowned self] _ in .value(self.canOpenVideos) })(video))
  }

  private let unplayable = UnplayableVideo(name: "clip.mov", file: "servicio-1.mov", canConvert: true)

  func test034CA01CadaVideoQuedaAparteCopiadoPorPartes() throws {
    let added = try add([movie("Boda.MOV", "qt  "), movie("clip.mp4", "isom")])

    XCTAssertTrue(added.rejected.isEmpty)
    XCTAssertTrue(added.unplayable.isEmpty)
    XCTAssertEqual(added.contents.map { $0.title }, ["Boda.MOV", "clip.mp4"])
    XCTAssertTrue(added.contents.allSatisfy(ServiceFile.isVideo))
    let names = added.contents.map { $0.fragments.first?.video ?? "" }
    XCTAssertEqual(names.first?.hasSuffix(".mov"), true)
    XCTAssertEqual(names.last?.hasSuffix(".mp4"), true)
    XCTAssertTrue(names.allSatisfy(isServiceFileName))
    XCTAssertEqual(ServiceFile.namesIn(added.contents), Set(names))
    XCTAssertEqual(store.files[names[0]]?.count, 17)
  }

  func test034CA10ElTipoSeReconocePorElContenido() throws {
    let added = try add([
      folder.file("falso.mp4", Array("#!/bin/sh rm".utf8)), movie("foto.mov", "heic"), folder.file("corto.mp4", [0, 0]),
      folder.file("vacio.mp4", []),
    ])

    XCTAssertTrue(added.contents.isEmpty)
    XCTAssertTrue(added.unplayable.isEmpty)
    XCTAssertEqual(Set(added.rejected.map { $0.reason }), [.unsupported])
    XCTAssertTrue(store.files.isEmpty)
  }

  func test034CA01DiceCuandoNoSePudoLeerOGuardar() throws {
    store.canSave = false

    let added = try add([movie("clip.mp4", "isom"), folder.missing("usb.mp4")])

    XCTAssertEqual(added.rejected, [RejectedFile(name: "clip.mp4", reason: .notSaved), RejectedFile(name: "usb.mp4", reason: .unreadable)])
  }

  func test034CA08UnVideoQueNoSeAbreNoSeAgrega() throws {
    canOpenVideos = false

    let added = try add([movie("clip.mov", "qt  ")])

    XCTAssertTrue(added.contents.isEmpty)
    XCTAssertTrue(added.rejected.isEmpty)
    XCTAssertEqual(added.unplayable.map { $0.name }, ["clip.mov"])
    XCTAssertEqual(added.unplayable.first?.canConvert, true)
    XCTAssertEqual(Array(store.files.keys), added.unplayable.map { $0.file })
  }

  func test034CA08NoOfreceConvertirLoQueNoSePuedeConvertir() throws {
    canOpenVideos = false
    converter.canDo = false

    XCTAssertEqual(try add([movie("clip.mov", "qt  ")]).unplayable.map { $0.canConvert }, [false])
  }

  func test034CA09AgregaElResultadoYBorraLaCopiaQueNoSeAbria() throws {
    store.files["servicio-1.mov"] = Data([1])

    let content = try convert(unplayable)

    XCTAssertEqual(content?.title, "clip.mov")
    XCTAssertEqual(converter.converted.count, 1)
    XCTAssertEqual(content?.fragments.first?.video, converter.converted.first?.1)
    XCTAssertEqual(converter.converted.first?.0, "servicio-1.mov")
    XCTAssertTrue(isServiceFileName(converter.converted.first?.1 ?? ""))
    XCTAssertTrue(store.files.isEmpty)
  }

  func test034CA09SiFallaOSeCancelaNoAgregaNada() throws {
    store.files["servicio-1.mov"] = Data([1])
    converter.succeeds = false

    XCTAssertNil(try convert(unplayable))
    XCTAssertTrue(store.files.isEmpty)
  }

  func test034CA09CompruebaElResultadoAntesDeAgregarlo() throws {
    store.files["servicio-1.mov"] = Data([1])
    canOpenVideos = false

    XCTAssertNil(try convert(unplayable))
    let result = try XCTUnwrap(converter.converted.first?.1)
    XCTAssertEqual(store.deletedNames.filter { $0 == result }.count, 1)
  }

  func test034CA01ElVideoSeGuardaYSeRecuperaComoFragmento() throws {
    let video = ServiceFile.video(id: "v", name: "clip.mp4", file: "servicio-1.mp4")

    let fragment = try XCTUnwrap(video.fragments.first)
    XCTAssertEqual(video.fragments.count, 1)
    XCTAssertEqual(try fragmentFromJson(fragmentToJson(fragment)), fragment)
    XCTAssertFalse(ServiceFile.isPdf(video))
  }
}
