import AppKit
import Core

public final class BackgroundSwatch: NSButton, PaletteObserver {
  private let gradientLayer = CAGradientLayer()
  private let imageLayer = CALayer()
  private let mark = IconView(nil, size: 18, color: { _ in .white })
  private let isChosen: Bool
  private let onTap: () -> Void

  public init(tooltip: String, isSelected: Bool, style: OutputBackgroundStyle?, image: CGImage?, onTap: @escaping () -> Void) {
    isChosen = isSelected
    self.onTap = onTap
    super.init(frame: .zero)
    title = ""
    isBordered = false
    focusRingType = .none
    translatesAutoresizingMaskIntoConstraints = false
    toolTip = tooltip
    setAccessibilityLabel(tooltip)
    target = self
    action = #selector(pressed)
    wantsLayer = true
    layer?.cornerRadius = Spacing.small
    layer?.borderWidth = 2
    layer?.masksToBounds = true
    widthAnchor.constraint(equalToConstant: 56).isActive = true
    heightAnchor.constraint(equalToConstant: 38).isActive = true
    if let style = style {
      style.apply(to: gradientLayer)
      layer?.addSublayer(gradientLayer)
    }
    if let image = image {
      imageLayer.contents = image
      imageLayer.contentsGravity = .resizeAspectFill
      imageLayer.masksToBounds = true
      layer?.addSublayer(imageLayer)
    }
    let icon: AppIcon? = image != nil ? nil : (style == nil ? .add : (isSelected ? .check : nil))
    mark.icon = icon
    if style == nil { mark.color = { $0.text } }
    mark.translatesAutoresizingMaskIntoConstraints = false
    addSubview(mark)
    NSLayoutConstraint.activate([
      mark.centerXAnchor.constraint(equalTo: centerXAnchor), mark.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
  }

  public required init?(coder: NSCoder) { nil }

  public override var acceptsFirstResponder: Bool { true }

  public override func layout() {
    super.layout()
    withoutAnimation {
      gradientLayer.frame = bounds
      imageLayer.frame = bounds.insetBy(dx: 2, dy: 2)
    }
  }

  public override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    paletteDidChange()
  }

  public func paletteDidChange() {
    layer?.borderColor = (isChosen ? palette.accent : palette.border).cgColor
  }

  @objc private func pressed() { onTap() }
}
