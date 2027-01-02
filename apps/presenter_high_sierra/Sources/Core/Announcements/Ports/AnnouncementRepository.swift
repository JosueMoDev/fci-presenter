public protocol AnnouncementRepository: AnyObject {
  func watchAll() -> Feed<[Announcement]>

  func find(_ id: String) -> Deferred<Announcement?>

  func save(_ announcement: Announcement) -> Deferred<Void>

  func delete(_ id: String) -> Deferred<Void>
}
