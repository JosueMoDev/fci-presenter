import AppKit

public final class GapView: NSView {
  private let size: CGFloat
  private var sizing: [NSLayoutConstraint] = []
  private var sizedAlong: NSUserInterfaceLayoutOrientation??

  public init(size: CGFloat) {
    self.size = size
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
  }

  public required init?(coder: NSCoder) { nil }

  public override func viewDidMoveToSuperview() {
    super.viewDidMoveToSuperview()
    needsUpdateConstraints = true
  }

  public override func updateConstraints() {
    let orientation = (superview as? NSStackView)?.orientation
    if sizedAlong == nil || sizedAlong != .some(orientation) {
      sizedAlong = .some(orientation)
      NSLayoutConstraint.deactivate(sizing)
      sizing = constraints(along: orientation)
      NSLayoutConstraint.activate(sizing)
    }
    super.updateConstraints()
  }

  private func constraints(along orientation: NSUserInterfaceLayoutOrientation?) -> [NSLayoutConstraint] {
    let width = widthAnchor.constraint(equalToConstant: size)
    let height = heightAnchor.constraint(equalToConstant: size)
    switch orientation {
    case .vertical?: return [height]
    case .horizontal?: return [width]
    default: return [width, height]
    }
  }
}
