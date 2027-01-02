import AppKit

public final class LoadingLine: NSView, PaletteObserver {
  private let bar = CALayer()

  public var isLoading = false { didSet { if isLoading != oldValue { refresh() } } }

  public init() {
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    wantsLayer = true
    layer?.masksToBounds = true
    layer?.addSublayer(bar)
    heightAnchor.constraint(equalToConstant: 2).isActive = true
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
    refresh()
  }

  private func refresh() {
    layer?.backgroundColor = isLoading ? palette.accent.withAlphaComponent(0.25).cgColor : NSColor.clear.cgColor
    bar.backgroundColor = palette.accent.cgColor
    bar.removeAllAnimations()
    bar.isHidden = !isLoading
    let width = bounds.width
    guard isLoading, width > 0 else { return }
    withoutAnimation { bar.frame = CGRect(x: -width * 0.4, y: 0, width: width * 0.4, height: bounds.height) }
    guard !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else {
      withoutAnimation { bar.frame.origin.x = 0 }
      return
    }
    let move = CABasicAnimation(keyPath: "position.x")
    move.fromValue = -width * 0.2
    move.toValue = width * 1.2
    move.duration = 1.2
    move.repeatCount = .infinity
    bar.add(move, forKey: "loading")
  }
}
