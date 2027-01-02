import AppKit
import Core

public final class LiveOutputView: LiveView {
  public let canvas = OutputCanvas(frame: .zero)
  private let context: AppContext
  private let outputId: String?
  private let isPreview: Bool
  public var fixedState: ProjectionState? { didSet { render() } }
  public var textSize: OutputTextSize? { didSet { render() } }
  public var imageShade: ImageShade? { didSet { render() } }
  public var showsAnimation = true { didSet { render() } }
  public var isAnimated = true { didSet { render() } }
  public var theme: ProjectionTheme? { didSet { render() } }
  private var lastPlayer: AnyObject?

  public init(context: AppContext, outputId: String?, isPreview: Bool) {
    self.context = context
    self.outputId = outputId
    self.isPreview = isPreview
    super.init(frame: .zero)
    canvas.translatesAutoresizingMaskIntoConstraints = false
    _ = pin(canvas)
    let refresh: () -> Void = { [weak self] in self?.render() }
    onChange(context.projection.store, refresh)
    onChange(context.apart.store, refresh)
    onChange(context.background.store, refresh)
    onChange(context.settings.store, refresh)
    onChange(context.video.store, refresh)
    onChange(context.animation.store, refresh)
    onChange(context.songRotations.live, refresh)
    onChange(context.backgroundImage.store, refresh)
    onChange(context.songBackgrounds.store, refresh)
    watch(context.pictures.store) { [weak self] cache in
      self?.canvas.pictures = cache
      self?.render()
    }
  }

  public required init?(coder: NSCoder) { nil }

  public override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    render()
  }

  private var reducesMotion: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }

  public func render() {
    guard window != nil || !isPreview else { return }
    let projection: ProjectionState
    if let fixed = fixedState {
      projection = fixed
    } else if let id = outputId {
      projection = context.apart.projectionOf(id, main: context.projection.state)
    } else {
      projection = context.projection.state
    }
    let songId = liveSongIn(projection)?.id
    let shown = context.songRotations.shownBackground(songId)
    let settings = context.settings.state
    var scene = OutputScene(state: projection)
    scene.background = context.background.state
    scene.image = shown.image
    scene.fadesImage = shown.fades
    scene.motion = shown.motion
    scene.theme = theme ?? settings.theme
    scene.textSize = textSize ?? outputId.map { settings.textSizeOf($0) } ?? .normal
    scene.imageShade = imageShade ?? outputId.map { settings.imageShadeOf($0) } ?? .full
    scene.isAnimated = isAnimated && !(isPreview && reducesMotion)
    let isApart = outputId.map { context.apart.state[$0] != nil } ?? false
    scene.animation = showsAnimation && !isApart ? context.animation.live : nil
    let player = context.video.state.clip?.player
    if player !== lastPlayer {
      lastPlayer = player
      canvas.use(player: player)
    }
    canvas.render(scene)
  }
}
