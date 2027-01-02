public enum ServiceSection: String, CaseIterable {
  case reading, music, verses, announcements, files

  public static func of(_ origin: ContentOrigin) -> ServiceSection {
    switch origin.module {
    case Song.module: return .music
    case Announcement.module: return .announcements
    case ServiceFile.module: return .files
    default: return .verses
    }
  }
}

public enum ServiceStep: String, CaseIterable {
  case welcome, reading, music, sermon, announcements, files
}
