import AppKit
import Core

public struct PointsLayout {
  private static let aloneFactor: CGFloat = 0.086
  private static let listFactor: CGFloat = 0.06
  private static let leastUnbroken: CGFloat = 0.85
  private static let subpointFactor: CGFloat = 0.72
  private static let gapFactor: CGFloat = 0.32
  private static let lineHeight: CGFloat = 1.2
  private static let pastOpacity: CGFloat = 0.5

  public let slide: PointsSlide
  public let fontSize: CGFloat

  public static func largestThatFit(_ slide: PointsSlide, _ area: CGSize, unit: CGFloat, textSize: OutputTextSize) -> PointsLayout {
    let layoutOf = { (size: CGFloat) in PointsLayout(slide: slide, fontSize: size) }
    let isAlone = slide.mode == .oneByOne
    let largest = largestThat(
      { layoutOf($0).fits(area) }, wanted: unit * (isAlone ? aloneFactor : listFactor) * CGFloat(textSize.factor))
    if isAlone { return layoutOf(largest) }
    let unbroken = largestThat({ layoutOf($0).isUnbroken(area) }, wanted: largest)
    return layoutOf(unbroken >= largest * leastUnbroken ? unbroken : largest)
  }

  public var gap: CGFloat { fontSize * PointsLayout.gapFactor }

  public var numberWidth: CGFloat {
    slide.points.map { ceil(numberOf($0).size().width) }.max() ?? 0
  }

  public func numberOf(_ point: SlidePoint) -> NSAttributedString {
    look(point, fontSize, .semibold).with(color: shown(OutputStyle.warmLine, point)).string("\(point.number)")
  }

  public func textOf(_ point: SlidePoint) -> NSAttributedString { spanOf(point, point.text, fontSize, .semibold) }

  public func subpointsOf(_ point: SlidePoint) -> [NSAttributedString] {
    point.subpoints.map { spanOf(point, $0, fontSize * PointsLayout.subpointFactor, .regular) }
  }

  private func spanOf(_ point: SlidePoint, _ text: StyledText, _ size: CGFloat, _ weight: NSFont.Weight) -> NSAttributedString {
    styledString(text, look(point, size, weight), highlight: shown(OutputStyle.warmLine, point))
  }

  private func look(_ point: SlidePoint, _ size: CGFloat, _ weight: NSFont.Weight) -> TextLook {
    TextLook(font: .systemFont(ofSize: size, weight: weight), color: shown(.white, point), lineHeight: PointsLayout.lineHeight)
  }

  private func shown(_ color: NSColor, _ point: SlidePoint) -> NSColor {
    point.isPast ? color.withAlphaComponent(PointsLayout.pastOpacity) : color
  }

  private var texts: [NSAttributedString] { slide.points.flatMap { [textOf($0)] + subpointsOf($0) } }

  private func fits(_ area: CGSize) -> Bool {
    let width = area.width - numberWidth - gap
    if width <= 0 { return false }
    let all = texts
    var height = gap * CGFloat(max(0, all.count - 1))
    for text in all {
      if TextMeasure.longestWord(text) > width { return false }
      height += TextMeasure.height(text, width: width)
    }
    return height <= area.height
  }

  private func isUnbroken(_ area: CGSize) -> Bool {
    let width = area.width - numberWidth - gap
    return texts.allSatisfy { TextMeasure.lineWidth($0) <= width }
  }
}
