import Core
import Foundation

public struct AppPorts {
  public let songs: SongRepository
  public let announcements: AnnouncementRepository
  public let servicePlan: ServicePlanRepository
  public let settings: SettingsStore
  public let session: SessionStore
  public let bibles: BibleProvider
  public let locations: LocationAccess
  public let assets: AssetStore
  public let pdfReader: PdfReader
  public let displays: DisplayGateway
  public let alarm: Alarm?
  public let videoConverter: VideoConverter?
  public let now: () -> Date

  public init(
    songs: SongRepository, announcements: AnnouncementRepository, servicePlan: ServicePlanRepository, settings: SettingsStore,
    session: SessionStore, bibles: BibleProvider, locations: LocationAccess, assets: AssetStore, pdfReader: PdfReader,
    displays: DisplayGateway, alarm: Alarm?, videoConverter: VideoConverter? = nil, now: @escaping () -> Date = Date.init
  ) {
    self.songs = songs
    self.announcements = announcements
    self.servicePlan = servicePlan
    self.settings = settings
    self.session = session
    self.bibles = bibles
    self.locations = locations
    self.assets = assets
    self.pdfReader = pdfReader
    self.displays = displays
    self.alarm = alarm
    self.videoConverter = videoConverter
    self.now = now
  }
}
