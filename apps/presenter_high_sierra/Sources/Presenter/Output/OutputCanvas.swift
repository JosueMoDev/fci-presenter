import AVFoundation
import AppKit
import Core

public final class OutputCanvas: NSView {
  private let root = CALayer()
  private let black = CALayer()
  private let background = OutputBackgroundLayer()
  private let scrim = TextScrimLayer()
  private let motionLayer = OutputMotionLayer()
  private let animationLayer = OutputAnimationLayer()
  private let pictureLayer = CALayer()
  private let textLayer = OutputTextLayer()
  private let clockLayer = OutputClockLayer()
  private let cardLayer = OutputCardLayer()
  private let pointsLayer = OutputPointsLayer()
  private let visitorsLayer = OutputVisitorsLayer()
  private var videoLayer: AVPlayerLayer?
  private(set) var scene: OutputScene?
  private var shownState = ProjectionState()
  private var picture: CGImage?
  private var pictureRequest = 0
  public var pictures: PictureCache? { didSet { if let scene = scene { follow(scene.state) } } }
  public var animationZoom: CGFloat = 1 { didSet { animationLayer.zoom = animationZoom } }

  public override init(frame: NSRect) {
    super.init(frame: frame)
    layer = root
    wantsLayer = true
    root.backgroundColor = NSColor.black.cgColor
    root.isGeometryFlipped = true
    root.actions = quietActions
    pictureLayer.contentsGravity = .resizeAspect
    pictureLayer.backgroundColor = OutputStyle.black.cgColor
    black.backgroundColor = OutputStyle.black.cgColor
    for piece in allLayers {
      piece.actions = quietActions
      piece.isHidden = true
      root.addSublayer(piece)
    }
    setAccessibilityElement(false)
  }

  public required init?(coder: NSCoder) { nil }

  public override var isFlipped: Bool { true }

  public override var wantsUpdateLayer: Bool { true }

  private var allLayers: [CALayer] {
    [background, scrim, motionLayer, pictureLayer, animationLayer, textLayer, clockLayer, cardLayer, pointsLayer, visitorsLayer, black]
  }

  public override func layout() {
    super.layout()
    withoutAnimation {
      for piece in allLayers { piece.frame = bounds }
      layoutVideo()
    }
  }

  public override func viewDidChangeBackingProperties() {
    super.viewDidChangeBackingProperties()
    let scale = window?.backingScaleFactor ?? 1
    for piece in allLayers { piece.contentsScale = scale }
    if let displayId = window?.screen?.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber {
      motionLayer.use(displayId: displayId.uint32Value)
      animationLayer.use(displayId: displayId.uint32Value)
    }
  }

  public override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    viewDidChangeBackingProperties()
    if window == nil {
      motionLayer.stop()
      animationLayer.stop()
    } else if let scene = scene {
      draw(scene)
    }
  }

  public func use(player: AVPlayer?) {
    if let player = player {
      let video = videoLayer ?? AVPlayerLayer()
      video.player = player
      video.videoGravity = .resizeAspect
      video.backgroundColor = OutputStyle.black.cgColor
      video.actions = quietActions
      if videoLayer == nil { root.insertSublayer(video, above: pictureLayer) }
      videoLayer = video
      layoutVideo()
    } else {
      videoLayer?.player = nil
      videoLayer?.removeFromSuperlayer()
      videoLayer = nil
    }
    if let scene = scene { draw(scene) }
  }

  public func render(_ next: OutputScene) {
    let stateChanged = scene?.state != next.state
    scene = next
    if stateChanged { follow(next.state) }
    draw(next)
  }

  private func layoutVideo() {
    videoLayer?.frame = bounds
  }

  private func follow(_ state: ProjectionState) {
    pictureRequest += 1
    let request = pictureRequest
    guard let wanted = state.liveFragment?.picture, let pictures = pictures else {
      show(state, nil)
      return
    }
    let ready = pictures.take(wanted)
    if let ready = ready { show(state, ready) }
    let isWanted = { [weak self] in self?.pictureRequest == request && self?.pictures === pictures }
    let loading: Deferred<Void> =
      ready != nil
      ? .value(())
      : pictures.load(wanted, isWanted: isWanted).map { [weak self] image in
        guard isWanted(), let image = image else { return }
        self?.show(state, image)
        if let scene = self?.scene { self?.draw(scene) }
      }
    loading.onValue {
      let neighbors = OutputCanvas.neighborsOf(state)
      _ = Deferred.sequence(neighbors.map { neighbor in { isWanted() ? pictures.prepare(neighbor, isWanted: isWanted) : .value(()) } })
    }
  }

  private var pictureSize: CGSize {
    let scale = window?.backingScaleFactor ?? 1
    return CGSize(width: bounds.width * scale, height: bounds.height * scale)
  }

  private static func neighborsOf(_ state: ProjectionState) -> [Core.Picture] {
    let fragments = state.liveContent?.fragments ?? []
    guard let live = fragments.firstIndex(where: { $0 == state.liveFragment }) else { return [] }
    var found: [Core.Picture] = []
    if live + 1 < fragments.count, let next = fragments[live + 1].picture { found.append(next) }
    if live > 0, let previous = fragments[live - 1].picture { found.append(previous) }
    return found
  }

  private func show(_ state: ProjectionState, _ image: CGImage?) {
    picture = image
    shownState = state
  }

  private func draw(_ scene: OutputScene) {
    let state = shownState.with(mode: scene.state.mode)
    withoutAnimation {
      guard state.mode != .black else {
        allLayers.forEach { $0.isHidden = $0 !== black }
        videoLayer?.isHidden = true
        return
      }
      black.isHidden = true
      let fragment = state.mode == .normal ? state.liveFragment : nil
      drawBackdrop(scene, fragment)
      drawAnimation(scene, fragment)
      drawWords(scene, fragment)
    }
  }

  private func drawBackdrop(_ scene: OutputScene, _ fragment: Fragment?) {
    let showsVideo = fragment?.video != nil && videoLayer != nil
    let showsPicture = !showsVideo && fragment?.picture != nil && picture != nil
    videoLayer?.isHidden = !showsVideo
    pictureLayer.isHidden = !showsPicture
    pictureLayer.contents = showsPicture ? picture : nil
    let covered = showsVideo || showsPicture
    background.isHidden = covered
    if !covered { background.show(style: scene.background, image: scene.image, fades: scene.fadesImage) }
    let hasText = fragment != nil && fragment?.picture == nil && fragment?.video == nil && fragment?.layout != .lowerCard
    scrim.isHidden = covered || scene.image == nil || !hasText
    if !scrim.isHidden { scrim.show(scene.imageShade.factor) }
    if let motion = scene.motion, !covered {
      motionLayer.isHidden = false
      motionLayer.show(motion: motion.motion, tempo: motion.tempo, style: scene.background, isOverImage: scene.image != nil, isAnimated: scene.isAnimated)
    } else {
      motionLayer.isHidden = true
      motionLayer.stop()
    }
  }

  private func drawAnimation(_ scene: OutputScene, _ fragment: Fragment?) {
    let isObstructed = fragment?.video != nil || fragment?.picture?.page != nil
    if let animation = scene.animation, !isObstructed {
      animationLayer.isHidden = false
      animationLayer.show(animation, isAnimated: scene.isAnimated)
    } else {
      animationLayer.isHidden = true
      animationLayer.stop()
    }
  }

  private func drawWords(_ scene: OutputScene, _ fragment: Fragment?) {
    [textLayer, clockLayer, cardLayer, pointsLayer, visitorsLayer].forEach { $0.isHidden = true }
    guard let fragment = fragment, fragment.picture == nil, fragment.video == nil else { return }
    let theme = scene.animation == nil ? scene.theme : scene.theme.with(hasShadow: true)
    let isShaded = scene.motion != nil
    if let slide = fragment.points {
      pointsLayer.isHidden = false
      pointsLayer.textSize = scene.textSize
      pointsLayer.slide = slide
      return
    }
    switch fragment.layout {
    case .lowerCard:
      cardLayer.isHidden = false
      cardLayer.textSize = scene.textSize
      cardLayer.show(fragment, isAnimated: scene.isAnimated)
    case .clock, .clockEnding:
      clockLayer.isHidden = false
      clockLayer.theme = theme
      clockLayer.textSize = scene.textSize
      clockLayer.isShaded = isShaded
      clockLayer.fragment = fragment
    case .visitors:
      visitorsLayer.isHidden = false
      visitorsLayer.theme = theme
      visitorsLayer.textSize = scene.textSize
      visitorsLayer.isShaded = isShaded
      visitorsLayer.show(fragment, isAnimated: scene.isAnimated)
    default:
      textLayer.isHidden = false
      textLayer.theme = theme
      textLayer.textSize = scene.textSize
      textLayer.isShaded = isShaded
      textLayer.fragment = fragment
    }
  }
}
