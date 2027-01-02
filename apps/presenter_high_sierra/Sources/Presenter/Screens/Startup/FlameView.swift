import AppKit

public final class LoadingFlame: NSView, PaletteObserver {
  public static let size: CGFloat = 220
  public static let fillTime: TimeInterval = 0.4
  private static let viewBox = CGRect(x: -8, y: 2, width: 88, height: 88)
  private let empty = CAShapeLayer()
  private let filled = CAShapeLayer()
  private let mask = CALayer()
  private let flame: CGPath
  private var shownProgress: CGFloat = 0
  public var onFilled: (() -> Void)?

  public override init(frame: NSRect) {
    let joined = CGMutablePath()
    flamePaths.map(pathFromSvg).forEach { joined.addPath($0) }
    flame = joined
    super.init(frame: frame)
    translatesAutoresizingMaskIntoConstraints = false
    wantsLayer = true
    let scale = LoadingFlame.size / LoadingFlame.viewBox.width
    let box = LoadingFlame.viewBox
    var transform = CGAffineTransform(a: scale, b: 0, c: 0, d: -scale, tx: -box.minX * scale, ty: LoadingFlame.size + box.minY * scale)
    let placed = flame.copy(using: &transform) ?? flame
    empty.path = placed
    filled.path = placed
    mask.backgroundColor = NSColor.black.cgColor
    mask.anchorPoint = .zero
    filled.mask = mask
    layer?.addSublayer(empty)
    layer?.addSublayer(filled)
    NSLayoutConstraint.activate([
      widthAnchor.constraint(equalToConstant: LoadingFlame.size), heightAnchor.constraint(equalToConstant: LoadingFlame.size),
    ])
    setAccessibilityElement(false)
  }

  public required init?(coder: NSCoder) { nil }

  public func paletteDidChange() { refresh() }

  public override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    refresh()
  }

  public override func layout() {
    super.layout()
    withoutAnimation {
      empty.frame = bounds
      filled.frame = bounds
      mask.frame = maskFrame(shownProgress)
    }
  }

  public func show(progress: Double) {
    let next = CGFloat(min(max(progress, 0), 1))
    guard next != shownProgress else { return }
    shownProgress = next
    CATransaction.begin()
    CATransaction.setAnimationDuration(LoadingFlame.fillTime)
    CATransaction.setCompletionBlock { [weak self] in
      guard let self = self, self.shownProgress == next else { return }
      self.empty.isHidden = next >= 1
      self.onFilled?()
    }
    mask.frame = maskFrame(next)
    CATransaction.commit()
  }

  private func maskFrame(_ progress: CGFloat) -> CGRect {
    let box = flame.boundingBoxOfPath
    let scale = LoadingFlame.size / LoadingFlame.viewBox.width
    let level = LoadingFlame.size - (box.maxY - box.height * progress - LoadingFlame.viewBox.minY) * scale
    return CGRect(x: 0, y: 0, width: LoadingFlame.size, height: max(0, level))
  }

  private func refresh() {
    empty.fillColor = palette.border.cgColor
    filled.fillColor = palette.accent.cgColor
  }
}

public final class FlameView: LiveView {
  public let flame = LoadingFlame()
  private let label: AppLabel

  public init(label text: String) {
    label = AppLabel(text, font: AppFont.regular(16))
    super.init(frame: .zero)
    label.attributedStringValue = NSAttributedString(string: text, attributes: [.font: AppFont.regular(16), .kern: 3])
    let content = column([flame, label], spacing: Spacing.medium, alignment: .centerX)
    addSubview(content)
    NSLayoutConstraint.activate([
      content.centerXAnchor.constraint(equalTo: centerXAnchor), content.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
    setAccessibilityElement(true)
    setAccessibilityRole(.progressIndicator)
    setAccessibilityLabel(text)
  }

  public required init?(coder: NSCoder) { nil }

  public func show(progress: Double) {
    flame.show(progress: progress)
    setAccessibilityValue("\(Int((min(max(progress, 0), 1) * 100).rounded())) %")
  }
}
