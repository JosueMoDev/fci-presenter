import Core
import Foundation
import Infrastructure
import XCTest

private final class FakeLocationAccess: LocationAccess {
  let home: String
  var denied: Set<String> = []

  init(_ home: String) { self.home = home }

  func choose() -> Deferred<AssetLocation?> { .value(nil) }

  func open(_ location: AssetLocation?) -> Deferred<AssetLocation?> {
    let opened = location ?? AssetLocation(path: home)
    return .value(denied.contains(opened.path) ? nil : opened)
  }

  func reveal(_ path: String) -> Deferred<Bool> { .value(true) }
}

struct NothingCopied: Error {}

class AssetFolderTestCase: XCTestCase {
  var root = URL(fileURLWithPath: "/")
  private let files = FileManager.default

  override func setUp() { root = temporaryFolder("assets") }

  override func tearDown() {
    chmodAll(root.path)
    try? files.removeItem(at: root)
  }

  private func chmodAll(_ path: String) {
    try? files.setAttributes([.posixPermissions: 0o755], ofItemAtPath: path)
    for name in (try? files.subpathsOfDirectory(atPath: path)) ?? [] {
      try? files.setAttributes([.posixPermissions: 0o755], ofItemAtPath: "\(path)/\(name)")
    }
  }

  func write(_ folder: String, _ contents: [String: String]) throws {
    try files.createDirectory(atPath: folder, withIntermediateDirectories: true)
    for (name, text) in contents { try Data(text.utf8).write(to: URL(fileURLWithPath: "\(folder)/\(name)")) }
  }

  func contentsOf(_ folder: String) -> [String: String] {
    var found: [String: String] = [:]
    for name in (try? files.subpathsOfDirectory(atPath: folder)) ?? [] {
      let path = "\(folder)/\(name)"
      var isFolder: ObjCBool = false
      guard files.fileExists(atPath: path, isDirectory: &isFolder), !isFolder.boolValue else { continue }
      found[name] = (try? String(contentsOfFile: path, encoding: .utf8)) ?? "?"
    }
    return found
  }

  func exists(_ path: String) -> Bool { files.fileExists(atPath: path) }

  func chmod(_ mode: Int, _ path: String) throws { try files.setAttributes([.posixPermissions: mode], ofItemAtPath: path) }

  func link(_ path: String, to destination: String) throws { try files.createSymbolicLink(atPath: path, withDestinationPath: destination) }
}

final class LocalAssetStoreTests: AssetFolderTestCase {
  private var access = FakeLocationAccess("/")
  private var store: LocalAssetStore!
  private var usb = AssetLocation(path: "/")
  private var oldFolder = ""
  private var newFolder = ""

  override func setUp() {
    super.setUp()
    let home = root.appendingPathComponent("home").path
    try? FileManager.default.createDirectory(atPath: home, withIntermediateDirectories: true)
    usb = AssetLocation(path: root.appendingPathComponent("usb").path)
    try? FileManager.default.createDirectory(atPath: usb.path, withIntermediateDirectories: true)
    access = FakeLocationAccess(home)
    store = LocalAssetStore(access)
    oldFolder = "\(home)/fci/assets"
    newFolder = "\(usb.path)/fci/assets"
  }

  private func copyToUsb(_ progress: ((Double) -> Void)? = nil) throws -> AssetCopy? {
    try awaited(store.copy(from: nil, to: usb, onProgress: { progress?($0) }))
  }

  private func unwrap(_ copy: AssetCopy?) throws -> AssetCopy {
    guard let copy = copy else { throw NothingCopied() }
    return copy
  }

  func testCA01OpeningCreatesTheFolderInspectingDoesNot() throws {
    XCTAssertEqual(try awaited(store.inspect(nil)).imageCount, 0)
    XCTAssertFalse(exists(oldFolder))
    XCTAssertEqual(try awaited(store.open(nil)), AssetFolderStatus(path: oldFolder, imageCount: 0))
    XCTAssertTrue(exists(oldFolder))
  }

  func testCA02CA06OpeningKeepsTheFilesAndCountsImages() throws {
    let files = ["a.jpg": "a", "B.PNG": "b", ".c.png": "c", "d.txt": "d"]
    try write(oldFolder, files)

    let status = try awaited(store.open(nil))

    XCTAssertEqual(status.imageCount, 2)
    XCTAssertEqual(status.fileCount, try FileManager.default.contentsOfDirectory(atPath: oldFolder).count)
    XCTAssertEqual(contentsOf(oldFolder), files)
    XCTAssertEqual(try awaited(store.images())?.map { $0.name }, ["a.jpg", "B.PNG"])
  }

  func testCA07ALocationWithoutAccessOrMissingIsUnavailable() throws {
    access.denied.insert(usb.path)

    XCTAssertFalse(try awaited(store.open(usb)).isAvailable)
    XCTAssertNil(try awaited(store.images()))
    XCTAssertNil(try awaited(store.read("a.jpg")))
    XCTAssertNil(try awaited(store.add(root.appendingPathComponent("a.jpg").path)))
    let missing = AssetLocation(path: root.appendingPathComponent("missing").path)
    XCTAssertFalse(try awaited(store.open(missing)).isAvailable)
    XCTAssertFalse(exists(missing.path))
  }

  func testCA08CopiesEverythingBeforeTheOriginalsAreRemoved() throws {
    let files = ["a.jpg": "a", "b.png": "b", "notes.txt": "n", ".x": "x"]
    try write(oldFolder, files)
    try write(oldFolder, [".DS_Store": "finder"])
    try write(access.home, ["personal.jpg": "mine"])
    var progress: [Double] = []

    let copy = try unwrap(try copyToUsb { progress.append($0) })

    XCTAssertEqual(contentsOf(newFolder), files)
    XCTAssertEqual(contentsOf(oldFolder).count, 5)
    XCTAssertEqual(progress, [0.25, 0.5, 0.75, 1])
    XCTAssertTrue(try awaited(store.removeOriginals(copy)))
    XCTAssertEqual(contentsOf(newFolder), files)
    XCTAssertEqual(contentsOf(access.home), ["personal.jpg": "mine"])
    XCTAssertFalse(exists("\(access.home)/fci"))
  }

  func testCA11OtherThingsInsideFciAreKept() throws {
    try write(oldFolder, ["a.jpg": "a"])
    try write("\(access.home)/fci", ["other.txt": "mine"])

    _ = try awaited(store.removeOriginals(try unwrap(try copyToUsb())))

    XCTAssertEqual(contentsOf(access.home), ["fci/other.txt": "mine"])
    XCTAssertFalse(exists(oldFolder))
  }

  func testCA11TheChosenLocationItselfIsNeverRemoved() throws {
    let chosen = AssetLocation(path: root.appendingPathComponent("fci").path)
    try write(chosen.folder, ["a.jpg": "a"])

    let copy = try unwrap(try awaited(store.copy(from: chosen, to: usb, onProgress: { _ in })))
    _ = try awaited(store.removeOriginals(copy))

    XCTAssertTrue(exists(chosen.path))
    XCTAssertFalse(exists(chosen.folder))
  }

  func testCA10TheFilesOfTheNewFolderAreNeverReplaced() throws {
    try write(oldFolder, ["a.jpg": "old", "same.jpg": "s"])
    try write(newFolder, ["a.jpg": "new", "same.jpg": "s"])

    let copy = try unwrap(try copyToUsb())

    XCTAssertEqual(copy.newNames, ["a.jpg": "a (2).jpg", "same.jpg": "same.jpg"])
    XCTAssertEqual(contentsOf(newFolder), ["a.jpg": "new", "a (2).jpg": "old", "same.jpg": "s"])
    try awaited(store.undo(copy))
    XCTAssertEqual(contentsOf(newFolder), ["a.jpg": "new", "same.jpg": "s"])
    XCTAssertEqual(contentsOf(oldFolder), ["a.jpg": "old", "same.jpg": "s"])
  }

  func testCA09AFileThatCannotBeCopiedLeavesAllAsItWas() throws {
    let files = ["a.jpg": "a", "b.jpg": "b", "c.jpg": "c"]
    try write(oldFolder, files)
    try chmod(0o000, "\(oldFolder)/c.jpg")

    XCTAssertNil(try copyToUsb())

    try chmod(0o644, "\(oldFolder)/c.jpg")
    XCTAssertEqual(contentsOf(oldFolder), files)
    XCTAssertFalse(exists("\(usb.path)/fci"))
  }

  func testCA09ALocationThatCannotBeWrittenLeavesAll() throws {
    try write(oldFolder, ["a.jpg": "a"])
    try chmod(0o555, usb.path)

    XCTAssertNil(try copyToUsb())
    XCTAssertEqual(contentsOf(oldFolder), ["a.jpg": "a"])
  }

  func testCA09AnOriginalChangedAfterTheCopyIsNotRemoved() throws {
    try write(oldFolder, ["a.jpg": "a", "b.jpg": "b"])
    let copy = try unwrap(try copyToUsb())
    try write(oldFolder, ["b.jpg": "edited"])

    XCTAssertFalse(try awaited(store.removeOriginals(copy)))
    XCTAssertEqual(contentsOf(oldFolder), ["a.jpg": "a", "b.jpg": "edited"])
  }

  func testCA09ACopyThatDisappearedKeepsTheOriginals() throws {
    try write(oldFolder, ["a.jpg": "a"])
    let copy = try unwrap(try copyToUsb())
    try FileManager.default.removeItem(atPath: newFolder)

    XCTAssertFalse(try awaited(store.removeOriginals(copy)))
    XCTAssertEqual(contentsOf(oldFolder), ["a.jpg": "a"])
  }

  func testCA08WithSubfoldersThePreviousFolderIsKept() throws {
    try write(oldFolder, ["a.jpg": "a"])
    try write("\(oldFolder)/navidad", ["b.jpg": "b"])

    let copy = try unwrap(try copyToUsb())

    XCTAssertTrue(copy.hasSubfolders)
    XCTAssertFalse(try awaited(store.removeOriginals(copy)))
    XCTAssertEqual(contentsOf(oldFolder), ["a.jpg": "a", "navidad/b.jpg": "b"])
  }

  func testCA08TheSameFolderByAnotherPathLosesNothing() throws {
    try write(oldFolder, ["a.jpg": "a"])
    let linked = root.appendingPathComponent("link").path
    try link(linked, to: access.home)

    let copy = try awaited(store.copy(from: nil, to: AssetLocation(path: linked), onProgress: { _ in }))
    if let copy = copy { _ = try awaited(store.removeOriginals(copy)) }

    XCTAssertEqual(contentsOf(oldFolder), ["a.jpg": "a"])
  }

  func testCA08APreviousFolderDeletedByHandDoesNotStopIt() throws {
    let copy = try unwrap(try copyToUsb())

    XCTAssertEqual(copy.newNames, [:])
    XCTAssertTrue(try awaited(store.removeOriginals(copy)))
    XCTAssertEqual(contentsOf(newFolder), [:])
  }

  func testCA09AFolderCannotMoveInsideItself() throws {
    try write(oldFolder, ["a.jpg": "a"])
    let inside = AssetLocation(path: oldFolder.replacingOccurrences(of: "/assets", with: "/assets/x"))

    XCTAssertNil(try awaited(store.copy(from: nil, to: inside, onProgress: { _ in })))
    XCTAssertEqual(contentsOf(oldFolder), ["a.jpg": "a"])
  }

  func test007CA03AddingCopiesOnceAndKeepsTheOriginal() throws {
    _ = try awaited(store.open(nil))
    try write(root.appendingPathComponent("one").path, ["a.jpg": "1"])
    try write(root.appendingPathComponent("two").path, ["a.jpg": "2"])
    let one = root.appendingPathComponent("one/a.jpg").path

    XCTAssertEqual(try awaited(store.add(one)), "a.jpg")
    XCTAssertEqual(try awaited(store.add(one)), "a.jpg")
    XCTAssertEqual(try awaited(store.add(root.appendingPathComponent("two/a.jpg").path)), "a (2).jpg")
    XCTAssertEqual(contentsOf(oldFolder), ["a.jpg": "1", "a (2).jpg": "2"])
    XCTAssertEqual(contentsOf(root.appendingPathComponent("one").path), ["a.jpg": "1"])
    XCTAssertEqual(try awaited(store.read("a (2).jpg")), Data("2".utf8))
  }

  func test007CA10OnlyJpgAndPngAreAdded() throws {
    _ = try awaited(store.open(nil))
    try write(root.path, ["a.pdf": "a"])

    XCTAssertNil(try awaited(store.add(root.appendingPathComponent("a.pdf").path)))
    XCTAssertNil(try awaited(store.add(root.appendingPathComponent("missing.jpg").path)))
    XCTAssertEqual(contentsOf(oldFolder), [:])
  }

  func test007CA12DeletingNeverLeavesTheFolder() throws {
    try write(oldFolder, ["a.jpg": "a"])
    try write(access.home, ["b.jpg": "mine"])
    _ = try awaited(store.open(nil))

    XCTAssertFalse(try awaited(store.delete("../../b.jpg")))
    XCTAssertTrue(try awaited(store.delete("a.jpg")))
    XCTAssertFalse(try awaited(store.delete("a.jpg")))
    XCTAssertEqual(contentsOf(access.home), ["b.jpg": "mine"])
  }

  private let serviceName = "servicio-12ab.pdf"
  private let bytes = Data([1, 2, 3])

  func test033CA03SeGuardanSeLeenYSeBorran() throws {
    XCTAssertFalse(try awaited(store.save(serviceName, bytes)))
    _ = try awaited(store.open(nil))
    XCTAssertTrue(try awaited(store.save(serviceName, bytes)))
    XCTAssertEqual(try awaited(store.read(serviceName)), bytes)
    XCTAssertFalse(try awaited(store.save(serviceName, bytes)))
    XCTAssertTrue(try awaited(store.delete(serviceName)))
    XCTAssertNil(try awaited(store.read(serviceName)))
  }

  func test033NoAparecenEntreLasImagenesDeFondo() throws {
    _ = try awaited(store.open(nil))
    _ = try awaited(store.save("servicio-1.jpg", bytes))

    XCTAssertEqual(try awaited(store.images()), [])
    XCTAssertEqual(try awaited(store.read("servicio-1.jpg")), bytes)
  }

  func test033SoloAceptaNombresDeLaApp() throws {
    _ = try awaited(store.open(nil))
    for other in ["../servicio-1.pdf", "foto.jpg", "x.pdf"] { XCTAssertFalse(try awaited(store.save(other, bytes)), other) }
    XCTAssertEqual(contentsOf(oldFolder), [:])
  }

  private let videoName = "servicio-1a.mp4"

  func test034CA01SeGuardaPorPartesYSeSabeDondeEsta() throws {
    let source = root.appendingPathComponent("source.mp4")
    try Data([1, 2, 3]).write(to: source)

    XCTAssertFalse(try awaited(store.saveFile(videoName, from: source)))
    XCTAssertNil(try awaited(store.locate(videoName)))
    _ = try awaited(store.open(nil))
    XCTAssertNil(try awaited(store.locate(videoName)))
    XCTAssertTrue(try awaited(store.saveFile(videoName, from: source)))
    let located = try XCTUnwrap(try awaited(store.locate(videoName)))
    XCTAssertEqual(try Data(contentsOf: located), Data([1, 2, 3]))
    XCTAssertFalse(try awaited(store.saveFile(videoName, from: source)))
    XCTAssertEqual(try awaited(store.read(videoName)), Data([1, 2, 3]))
    XCTAssertEqual(try awaited(store.images()), [])
    XCTAssertNil(try awaited(store.locate("../\(videoName)")))
  }

  func test034CA01UnaCopiaInterrumpidaNoDejaRestos() throws {
    _ = try awaited(store.open(nil))

    XCTAssertFalse(try awaited(store.saveFile(videoName, from: root.appendingPathComponent("gone.mp4"))))
    XCTAssertNil(try awaited(store.locate(videoName)))
    XCTAssertEqual(contentsOf(oldFolder), [:])
  }
}
