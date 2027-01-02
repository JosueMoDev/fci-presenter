import Core
import Foundation

public final class AppContext {
  public let ports: AppPorts
  public let workspace = WorkspaceController()
  public let projection = ProjectionController()
  public let marks = MarkController()
  public let steps = ServiceStepController()
  public let verseFocus = VerseFocusController()
  public let background = OutputBackgroundController()
  public let queries = LibraryQueries()
  public let lineNumber: LineNumberController
  public let outputs: OutputsController
  public let apart: ApartOutputsController
  public let settings: SettingsController
  public let folder: AssetFolderController
  public let pictures: PictureCaches
  public let slideshow: SlideshowController
  public let video: VideoController
  public let clock: ServiceClockController
  public let animation: AnimationController
  public let backgroundImage: BackgroundImageController
  public let backgroundGroup: BackgroundGroupController
  public let songBackgrounds: SongBackgroundsController
  public let songRotations: SongRotations
  public let folderMove: AssetFolderMove
  public let servicePlan: ServicePlanController
  public let bible: BibleController
  public let relatedSongs: RelatedSongsFinder
  public let bibleMatches: BibleMatchesController
  public let fileImport: FileImportController
  public let gallery: ImageGalleryController
  public weak var prompts: Prompts?

  public init(ports: AppPorts) {
    self.ports = ports
    outputs = OutputsController(gateway: ports.displays)
    apart = ApartOutputsController(outputs: outputs)
    settings = SettingsController(store: ports.settings)
    let folder = AssetFolderController(assets: ports.assets, settings: settings)
    self.folder = folder
    let folderReady = { [weak folder] in folder?.ready ?? .value(()) }
    pictures = PictureCaches(outputs: outputs, assets: ports.assets, reader: ports.pdfReader, folderReady: folderReady)
    let pictures = self.pictures
    slideshow = SlideshowController(projection: projection, apart: apart) { [weak pictures] in pictures?.general }
    video = VideoController(projection: projection, apart: apart, assets: ports.assets, folderReady: folderReady)
    clock = ServiceClockController(settings: settings, projection: projection, apart: apart, alarm: ports.alarm, now: ports.now)
    animation = AnimationController(settings: settings)
    backgroundImage = BackgroundImageController(assets: ports.assets, folderReady: folderReady)
    backgroundGroup = BackgroundGroupController(images: backgroundImage, projection: projection)
    songBackgrounds = SongBackgroundsController(songs: ports.songs)
    let assets = ports.assets
    songRotations = SongRotations(
      backgrounds: songBackgrounds, generalImage: backgroundImage, generalGroup: backgroundGroup, projection: projection,
      apart: apart, makeImages: { BackgroundImageController(assets: assets, folderReady: folderReady) })
    folderMove = AssetFolderMove(
      folder: folder, settings: settings, backgroundImage: backgroundImage, backgroundGroup: backgroundGroup,
      songBackgrounds: songBackgrounds, songRotations: songRotations)
    servicePlan = ServicePlanController(repository: ports.servicePlan, assets: ports.assets)
    relatedSongs = RelatedSongsFinder(repository: ports.songs)
    bible = BibleController(
      source: ports.bibles, focus: verseFocus, settings: settings, workspace: workspace, projection: projection)
    bibleMatches = BibleMatchesController(bible: bible, queries: queries)
    gallery = ImageGalleryController(assets: ports.assets, folderReady: folderReady)
    fileImport = FileImportController(
      assets: ports.assets, reader: ports.pdfReader, converter: ports.videoConverter, folder: folder, video: video,
      servicePlan: servicePlan)
    lineNumber = LineNumberController(workspace: workspace)
    lineNumber.onProject = { [weak self] content, fragment in
      if content.origin.module == BibleChapter.module { self?.verseFocus.clear() }
      self?.projection.project(content, fragment)
    }
    servicePlan.onFinished = { [weak self] in
      self?.projection.clear()
      self?.animation.turnOff()
      self?.workspace.closeWhere { $0.module == Announcement.module || $0.module == ServiceFile.module }
    }
  }

  public func notify(_ text: String) { prompts?.notify(text) }
}
