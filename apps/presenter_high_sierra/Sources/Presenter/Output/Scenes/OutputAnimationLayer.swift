import AppKit
import Core

public final class OutputAnimationLayer: CALayer {
  private static let fullAt = 30.0

  private let stage = ShapeStage()
  private lazy var ticker = FrameTicker { [weak self] now in self?.move(now) }
  private var animation: OccasionAnimation?
  private var scene: AnimationScene?
  private var isAnimated = true
  private var startsFull = false
  private var startedAt: CFTimeInterval = 0
  private var seconds = 0.0
  public var zoom: CGFloat = 1

  public override init() {
    super.init()
    isGeometryFlipped = true
    actions = quietActions
    masksToBounds = true
    addSublayer(stage)
  }

  public override init(layer: Any) {
    super.init(layer: layer)
  }

  public required init?(coder: NSCoder) { nil }

  public override var contentsScale: CGFloat { didSet { stage.contentsScale = contentsScale } }

  public func use(displayId: CGDirectDisplayID) { ticker.use(displayId: displayId) }

  public func show(_ next: OccasionAnimation, isAnimated animated: Bool, startsFull full: Bool = false) {
    let isFirst = scene == nil
    if next != animation {
      animation = next
      scene = next.createScene()
    }
    startsFull = full
    if isFirst || animated != isAnimated {
      isAnimated = animated
      follow()
    } else {
      render()
    }
  }

  public func stop() { ticker.stop() }

  public override func layoutSublayers() {
    super.layoutSublayers()
    render()
  }

  private var first: Double { startsFull || !isAnimated ? OutputAnimationLayer.fullAt : 0 }

  private func follow() {
    ticker.stop()
    seconds = first
    startedAt = CACurrentMediaTime()
    render()
    if isAnimated && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion { ticker.start() }
  }

  private func move(_ now: CFTimeInterval) {
    seconds = first + now - startedAt
    render()
  }

  private func render() {
    guard let scene = scene, bounds.width > 0 else { return }
    let area = CGSize(width: bounds.width * zoom, height: bounds.height * zoom)
    withoutAnimation {
      stage.frame = CGRect(x: (bounds.width - area.width) / 2, y: (bounds.height - area.height) / 2, width: area.width, height: area.height)
      stage.show(scene.marks(area, seconds))
    }
  }
}
