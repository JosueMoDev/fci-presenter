import AppKit
import Core

public struct OutputScene {
  public var state: ProjectionState
  public var background: OutputBackgroundStyle = .purple
  public var image: CGImage?
  public var fadesImage = false
  public var motion: MotionBackground?
  public var theme = ProjectionTheme()
  public var textSize: OutputTextSize = .normal
  public var imageShade: ImageShade = .full
  public var isAnimated = true
  public var animation: OccasionAnimation?

  public init(state: ProjectionState) {
    self.state = state
  }
}
