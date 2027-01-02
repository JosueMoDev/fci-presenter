import AppKit
import Core

public final class OutputClockLayer: OutputPieceLayer {
  private static let measuredSize: CGFloat = 100
  private static let heightFactor: CGFloat = 0.42
  private static let maxHeightFactor: CGFloat = 0.8
  private static let digits = "0123456789"

  public var fragment: Fragment? { didSet { if fragment != oldValue { refresh() } } }
  public var theme = ProjectionTheme() { didSet { if theme != oldValue { refresh() } } }
  public var textSize: OutputTextSize = .normal { didSet { if textSize != oldValue { refresh() } } }
  public var isShaded = false { didSet { if isShaded != oldValue { refresh() } } }
  private var widths: [String: CGFloat] = [:]
  private var measuredTheme: ProjectionTheme?

  public override func arrange(_ screen: CGSize) {
    guard let fragment = fragment, screen.width > 0, screen.height > 0 else {
      words.painter = nil
      shade.show(around: nil, screenHeight: screen.height)
      return
    }
    if measuredTheme != theme {
      widths = [:]
      measuredTheme = theme
    }
    let digitWidth = OutputClockLayer.digits.map { widthOf(String($0)) }.max() ?? 0
    let symbolWidth = { (symbol: String) in OutputClockLayer.digits.contains(symbol) ? digitWidth : self.widthOf(symbol) }
    let symbols = fragment.text.map { String($0) }
    let width = symbols.map(symbolWidth).reduce(0, +)
    guard width > 0 else { return }
    let widest = screen.width * (1 - 2 * OutputStyle.marginFactor) / width
    let tallest = screen.height / OutputStyle.lineHeight / OutputClockLayer.measuredSize
    let scale = min(
      min(widest, tallest * OutputClockLayer.heightFactor * OutputStyle.scaleOf(theme.scale)) * CGFloat(textSize.factor),
      widest, tallest * OutputClockLayer.maxHeightFactor)
    let size = OutputClockLayer.measuredSize * scale
    let rowWidth = width * scale
    let rowHeight = size * OutputStyle.lineHeight
    let origin = CGPoint(x: (screen.width - rowWidth) / 2, y: (screen.height - rowHeight) / 2)
    shade.show(
      around: isShaded ? CGRect(origin: origin, size: CGSize(width: rowWidth, height: rowHeight)) : nil,
      screenHeight: screen.height)
    let isEnding = fragment.layout == .clockEnding
    let theme = self.theme
    let looks = isEnding ? [OutputStyle.endingHalo(size, theme), OutputStyle.ending(size, theme)] : [OutputStyle.text(size, theme)]
    words.painter = { _ in
      for look in looks {
        var x = origin.x
        let centered = look.with(alignment: .center)
        for symbol in symbols {
          let cell = symbolWidth(symbol) * scale
          TextPainter.draw(
            centered.string(symbol), in: CGRect(x: x - cell, y: origin.y, width: cell * 3, height: rowHeight),
            shadows: centered.shadows)
          x += cell
        }
      }
    }
    setAccessibilityLabel(fragment.text)
  }

  private func widthOf(_ symbol: String) -> CGFloat {
    if let known = widths[symbol] { return known }
    let width = OutputStyle.text(OutputClockLayer.measuredSize, theme).string(symbol).size().width
    widths[symbol] = width
    return width
  }

  private func setAccessibilityLabel(_ text: String) {
    name = text
  }
}
