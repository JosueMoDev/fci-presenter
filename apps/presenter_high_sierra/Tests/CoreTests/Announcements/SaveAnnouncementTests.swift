import Core
import XCTest

final class SaveAnnouncementTests: XCTestCase {
  func test041CA02ItsFirstLineNamesTheAnnouncement() throws {
    let repository = FakeAnnouncementRepository()

    let saved = try awaited(SaveAnnouncement(repository)(text: " Retiro\nde jóvenes\n\nDos ")).get()

    XCTAssertEqual(saved.title, "Retiro de jóvenes")
    XCTAssertEqual(saved.text, "Retiro\nde jóvenes\n\nDos")
    XCTAssertEqual(saved.toProjectable().fragments.count, 2)
    XCTAssertEqual(repository.saved, [saved])
  }

  func test041CA06SavingWithAnIdKeepsTheSameAnnouncement() throws {
    XCTAssertEqual(try awaited(SaveAnnouncement(FakeAnnouncementRepository())(text: "Retiro", id: "a")).get().id, "a")
  }

  func test041CA03RejectsAnAnnouncementWithoutText() throws {
    let repository = FakeAnnouncementRepository()

    XCTAssertEqual(try awaited(SaveAnnouncement(repository)(text: " \n\n ")), .failure(.missingText))
    XCTAssertTrue(repository.saved.isEmpty)
  }

  func testReportsWhenTheAnnouncementCouldNotBeStored() throws {
    let repository = FakeAnnouncementRepository()
    repository.failsSaving = true

    XCTAssertEqual(try awaited(SaveAnnouncement(repository)(text: "B")), .failure(.storage))
  }
}
