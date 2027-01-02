import AppKit
import Core

public final class OutputMotionLayer: CALayer {
  public static let stillBeat = 3.18
  private static let settleDuration = 0.6
  private static let fadeDuration = 1.5

  private let background = CAGradientLayer()
  private let leavingStage = ShapeStage()
  private let stage = ShapeStage()
  private lazy var ticker = FrameTicker { [weak self] now in self?.move(now) }
  private var motion: BackgroundMotion = .bars
  private var backgroundStyle: OutputBackgroundStyle = .purple
  private var tempo = Tempo(startedAt: Date())
  private var isOverImage = false
  private var isMoving = false
  private var palette = MotionPalette.of(.purple)
  private var oldPalette = MotionPalette.of(.purple)
  private var leaving: MotionScene?
  private var startedAt: CFTimeInterval = 0
  private var fadeStart: CFTimeInterval = -1000
  private var firstBeat = 0.0
  private var correction = 0.0
  private var shownBeat = OutputMotionLayer.stillBeat
  private var shownPalette = MotionPalette.of(.purple)
  private var hasStarted = false

  public override init() {
    super.init()
    isGeometryFlipped = true
    actions = quietActions
    background.actions = quietActions
    [background, leavingStage, stage].forEach(addSublayer)
  }

  public override init(layer: Any) {
    super.init(layer: layer)
  }

  public required init?(coder: NSCoder) { nil }

  public override var contentsScale: CGFloat {
    didSet { [background, leavingStage, stage].forEach { $0.contentsScale = contentsScale } }
  }

  public func use(displayId: CGDirectDisplayID) { ticker.use(displayId: displayId) }

  public func show(motion next: BackgroundMotion, tempo nextTempo: Tempo, style nextStyle: OutputBackgroundStyle, isOverImage overImage: Bool, isAnimated: Bool) {
    let before = motion
    let changed = hasStarted && (nextStyle != backgroundStyle || next != motion)
    let tempoChanged = hasStarted && nextTempo != tempo
    motion = next
    backgroundStyle = nextStyle
    tempo = nextTempo
    isOverImage = overImage
    background.isHidden = overImage
    if !hasStarted {
      palette = MotionPalette.of(nextStyle)
      oldPalette = palette
      shownPalette = palette
      hasStarted = true
    }
    if changed { change(before) }
    if isMoving && tempoChanged { start(from: shownBeat) }
    follow(isAnimated && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)
    if !isMoving { render(beat: shownBeat, palette: shownPalette, fade: 1) }
  }

  public func stop() {
    ticker.stop()
    isMoving = false
  }

  public override func layoutSublayers() {
    super.layoutSublayers()
    withoutAnimation { [background, leavingStage, stage].forEach { $0.frame = bounds } }
    render(beat: shownBeat, palette: shownPalette, fade: leaving == nil ? 1 : CGFloat(stage.opacity))
  }

  private func follow(_ moves: Bool) {
    guard moves != isMoving else { return }
    isMoving = moves
    if moves { return start(from: nil) }
    ticker.stop()
    leaving = nil
    shownBeat = OutputMotionLayer.stillBeat
    shownPalette = palette
  }

  private func start(from beat: Double?) {
    let now = CACurrentMediaTime()
    startedAt = now
    firstBeat = tempo.beatAt(Date())
    correction = beat.map { $0 - firstBeat } ?? 0
    ticker.start()
  }

  private func change(_ before: BackgroundMotion) {
    palette = MotionPalette.of(backgroundStyle)
    guard isMoving else {
      shownBeat = OutputMotionLayer.stillBeat
      shownPalette = palette
      return
    }
    oldPalette = shownPalette
    fadeStart = CACurrentMediaTime()
    leaving = before == motion ? nil : before.scene
  }

  private func move(_ now: CFTimeInterval) {
    let elapsed = now - startedAt
    let remaining = 1 - progress(elapsed, OutputMotionLayer.settleDuration)
    let fade = progress(now - fadeStart, OutputMotionLayer.fadeDuration)
    shownBeat = firstBeat + tempo.beatsIn(elapsed) + correction * remaining
    shownPalette = fade == 1 ? palette : oldPalette.towards(palette, CGFloat(fade))
    if fade == 1 { leaving = nil }
    render(beat: shownBeat, palette: shownPalette, fade: CGFloat(fade))
  }

  private func render(beat: Double, palette shown: MotionPalette, fade: CGFloat) {
    guard bounds.width > 0 else { return }
    withoutAnimation {
      background.colors = shown.background.map { $0.cgColor }
      background.startPoint = .zero
      background.endPoint = CGPoint(x: 1, y: 1)
      stage.show(motion.scene.marks(bounds.size, beat, shown))
      if let leaving = leaving {
        leavingStage.isHidden = false
        leavingStage.opacity = Float(1 - fade)
        stage.opacity = Float(fade)
        leavingStage.show(leaving.marks(bounds.size, beat, shown))
      } else {
        leavingStage.isHidden = true
        stage.opacity = 1
      }
    }
  }

  private func progress(_ elapsed: Double, _ total: Double) -> Double {
    let t = min(max(elapsed / total, 0), 1)
    return t < 0.5 ? 2 * t * t : 1 - pow(-2 * t + 2, 2) / 2
  }
}
