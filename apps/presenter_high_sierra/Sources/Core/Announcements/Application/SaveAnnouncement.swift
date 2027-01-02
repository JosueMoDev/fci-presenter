public final class SaveAnnouncement {
  private let repository: AnnouncementRepository

  public init(_ repository: AnnouncementRepository) {
    self.repository = repository
  }

  public func callAsFunction(text: String, id: String? = nil) -> Deferred<Result<Announcement, SaveFailure>> {
    let lines = projectableLines(text)
    guard let first = lines.first else { return .value(.failure(.missingText)) }
    let announcement = Announcement(
      id: id ?? newId(), title: first.components(separatedBy: "\n").joined(separator: " "), text: text.trimmed())
    return repository.save(announcement).map { .success(announcement) }.recover { _ in .failure(.storage) }
  }
}
