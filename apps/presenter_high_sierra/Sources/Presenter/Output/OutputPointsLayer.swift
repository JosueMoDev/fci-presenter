import AppKit
import Core

public final class OutputPointsLayer: OutputPieceLayer {
  private static let marginFactor: CGFloat = 0.06
  private static let topFactor: CGFloat = 0.038
  private static let bottomFactor: CGFloat = 0.04
  private static let topicGapFactor: CGFloat = 0.02
  private static let topicFactor: CGFloat = 0.029
  private static let topicColor = NSColor(hex: 0xFFFF_CF96)

  public var slide: PointsSlide? { didSet { if slide != oldValue { refresh() } } }
  public var textSize: OutputTextSize = .normal { didSet { if textSize != oldValue { refresh() } } }

  public override func arrange(_ screen: CGSize) {
    guard let slide = slide, screen.width > 0, screen.height > 0 else {
      words.painter = nil
      return
    }
    let unit = outputUnitOf(screen)
    let left = unit * OutputPointsLayer.marginFactor
    let width = screen.width - left * 2
    var top = unit * OutputPointsLayer.topFactor
    let bottom = screen.height - unit * OutputPointsLayer.bottomFactor
    var topic: (NSAttributedString, CGRect)?
    if !slide.topic.isEmpty {
      let look = TextLook(
        font: .systemFont(ofSize: unit * OutputPointsLayer.topicFactor, weight: .medium), color: OutputPointsLayer.topicColor,
        lineHeight: 1.2)
      let text = look.string(slide.topic)
      let height = TextMeasure.height(text, width: width)
      topic = (text, CGRect(x: left, y: top, width: width, height: height))
      top += height + unit * OutputPointsLayer.topicGapFactor
    }
    let area = CGSize(width: width, height: max(0, bottom - top))
    let layout = PointsLayout.largestThatFit(slide, area, unit: unit, textSize: textSize)
    let numberWidth = layout.numberWidth
    let textWidth = max(1, width - numberWidth - layout.gap)
    var rows: [(number: NSAttributedString?, text: NSAttributedString, height: CGFloat)] = []
    for point in slide.points {
      let text = layout.textOf(point)
      rows.append((layout.numberOf(point), text, TextMeasure.height(text, width: textWidth)))
      for subpoint in layout.subpointsOf(point) {
        rows.append((nil, subpoint, TextMeasure.height(subpoint, width: textWidth)))
      }
    }
    let listHeight = rows.map { $0.height }.reduce(0, +) + layout.gap * CGFloat(max(0, rows.count - 1))
    let listTop = top + (area.height - listHeight) / 2
    let gap = layout.gap
    words.painter = { _ in
      if let (text, frame) = topic { text.draw(with: frame, options: [.usesLineFragmentOrigin]) }
      var y = listTop
      for row in rows {
        if let number = row.number {
          number.draw(with: CGRect(x: left, y: y, width: numberWidth, height: row.height), options: [.usesLineFragmentOrigin])
        }
        row.text.draw(with: CGRect(x: left + numberWidth + gap, y: y, width: textWidth, height: row.height), options: [.usesLineFragmentOrigin])
        y += row.height + gap
      }
    }
  }
}
