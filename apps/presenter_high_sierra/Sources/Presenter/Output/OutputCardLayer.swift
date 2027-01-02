import AppKit
import Core
import QuartzCore

public final class OutputCardLayer: OutputPieceLayer {
  private static let gapFactor: CGFloat = 0.017
  private static let lineGapFactor: CGFloat = 0.028
  private static let lineLengthFactor: CGFloat = 0.14
  private static let shortLineFactor: CGFloat = 0.1
  private static let lineWidthFactor: CGFloat = 0.005
  private static let sideLineWidthFactor: CGFloat = 0.007
  private static let riseFactor: CGFloat = 0.04
  private static let riseDuration: CFTimeInterval = 0.6

  private let gradient = CAGradientLayer()
  public private(set) var fragment: Fragment?
  public var textSize: OutputTextSize = .normal { didSet { if textSize != oldValue { refresh() } } }

  public override init() {
    super.init()
    gradient.actions = quietActions
    insertSublayer(gradient, at: 0)
  }

  public override init(layer: Any) {
    super.init(layer: layer)
  }

  public required init?(coder: NSCoder) { nil }

  public func show(_ next: Fragment, isAnimated: Bool) {
    guard next != fragment else { return }
    fragment = next
    refresh()
    words.removeAnimation(forKey: "rise")
    guard isAnimated else { return }
    let rise = CABasicAnimation(keyPath: "transform.translation.y")
    rise.fromValue = bounds.height * OutputCardLayer.riseFactor
    rise.toValue = 0
    let fade = CABasicAnimation(keyPath: "opacity")
    fade.fromValue = 0
    fade.toValue = 1
    let group = CAAnimationGroup()
    group.animations = [rise, fade]
    group.duration = OutputCardLayer.riseDuration
    group.timingFunction = CAMediaTimingFunction(controlPoints: 0.215, 0.61, 0.355, 1)
    words.add(group, forKey: "rise")
  }

  public override func arrange(_ screen: CGSize) {
    gradient.frame = bounds
    guard let fragment = fragment, screen.width > 0, screen.height > 0 else {
      words.painter = nil
      return
    }
    let style = CardStyle.of(fragment.design)
    applyShade(style.shade)
    let layout = OutputCardLayer.layout(fragment, style: style, textSize: textSize, screen: screen)
    words.painter = { _ in layout() }
  }

  private func applyShade(_ shade: CardShade) {
    gradient.colors = shade.colors.map { $0.cgColor }
    gradient.locations = shade.stops.map { NSNumber(value: Double($0)) }
    gradient.startPoint = CGPoint(x: (shade.start.x + 1) / 2, y: (shade.start.y + 1) / 2)
    gradient.endPoint = CGPoint(x: (shade.end.x + 1) / 2, y: (shade.end.y + 1) / 2)
  }

  private static func layout(_ fragment: Fragment, style: CardStyle, textSize: OutputTextSize, screen: CGSize) -> () -> Void {
    let unit = outputUnitOf(screen)
    let topic = fragment.text
    let preacher = fragment.attribution ?? ""
    let gap = unit * gapFactor
    let hasBoth = !topic.isEmpty && !preacher.isEmpty
    let hasLineBetween = hasBoth && style.line == .between
    let isBeside = style.line == .left || style.line == .right
    let besideWidth = unit * (sideLineWidthFactor + lineGapFactor)
    let width = screen.width - unit * style.margin * 2 - (isBeside ? besideWidth : 0)
    let aroundWidth = unit * (shortLineFactor + lineGapFactor) * 2
    let lineHeight = unit * lineWidthFactor
    let sizes = OutputCardSizes.largestThatFit(
      topic: topic, preacher: preacher, style: style,
      area: CGSize(width: width, height: screen.height - unit * style.edge * 2),
      preacherWidth: style.line == .aroundName ? width - aroundWidth : width,
      separation: !hasBoth ? 0 : (hasLineBetween ? gap * 2 + lineHeight : gap), unit: unit, textSize: textSize)
    let align = style.textAlign
    let topicText = CardStyle.topicLook(sizes.topic).with(alignment: align).string(topic)
    let nameWidth = style.line == .aroundName ? width - aroundWidth : width
    let nameText = CardStyle.preacherLook(sizes.preacher, style.preacherWeight).with(alignment: align).string(preacher)
    let topicSize = topic.isEmpty ? .zero : OutputTextLayer.blockSize(topicText, width)
    let nameSize = preacher.isEmpty ? .zero : OutputTextLayer.blockSize(nameText, nameWidth)
    let shortLine = unit * shortLineFactor
    let lineGap = unit * lineGapFactor
    let nameRowWidth = style.line == .aroundName && !preacher.isEmpty ? nameSize.width + (shortLine + lineGap) * 2 : nameSize.width
    var rows: [(width: CGFloat, height: CGFloat)] = []
    if !topic.isEmpty { rows.append((topicSize.width, topicSize.height)) }
    if hasLineBetween { rows.append((unit * lineLengthFactor, lineHeight)) }
    if !preacher.isEmpty { rows.append((nameRowWidth, nameSize.height)) }
    let blockWidth = rows.map { $0.width }.max() ?? 0
    let blockHeight = rows.map { $0.height }.reduce(0, +) + gap * CGFloat(max(0, rows.count - 1))
    let outerWidth = blockWidth + (isBeside ? besideWidth : 0)
    let marginX = unit * style.margin
    let marginY = unit * style.edge
    let innerWidth = screen.width - marginX * 2
    let innerHeight = screen.height - marginY * 2
    let outerLeft = marginX + (innerWidth - outerWidth) * (style.alignment.x + 1) / 2
    let top = marginY + (innerHeight - blockHeight) * (style.alignment.y + 1) / 2
    let blockLeft = outerLeft + (style.line == .left ? besideWidth : 0)
    let rowLeft = { (rowWidth: CGFloat) -> CGFloat in
      switch align {
      case .left: return blockLeft
      case .right: return blockLeft + blockWidth - rowWidth
      default: return blockLeft + (blockWidth - rowWidth) / 2
      }
    }
    return {
      var y = top
      if !topic.isEmpty {
        topicText.draw(with: CGRect(x: rowLeft(topicSize.width), y: y, width: topicSize.width, height: topicSize.height), options: [.usesLineFragmentOrigin])
        y += topicSize.height + gap
      }
      if hasLineBetween {
        let length = unit * lineLengthFactor
        drawLine(CGRect(x: rowLeft(length), y: y, width: length, height: lineHeight))
        y += lineHeight + gap
      }
      if !preacher.isEmpty {
        var x = rowLeft(nameRowWidth)
        if style.line == .aroundName {
          drawLine(CGRect(x: x, y: y + (nameSize.height - lineHeight) / 2, width: shortLine, height: lineHeight))
          x += shortLine + lineGap
        }
        nameText.draw(with: CGRect(x: x, y: y, width: nameSize.width, height: nameSize.height), options: [.usesLineFragmentOrigin])
        if style.line == .aroundName {
          drawLine(CGRect(x: x + nameSize.width + lineGap, y: y + (nameSize.height - lineHeight) / 2, width: shortLine, height: lineHeight))
        }
      }
      if isBeside {
        let sideWidth = unit * sideLineWidthFactor
        let x = style.line == .left ? outerLeft : outerLeft + outerWidth - sideWidth
        drawLine(CGRect(x: x, y: top, width: sideWidth, height: blockHeight))
      }
    }
  }

  private static func drawLine(_ rect: CGRect) {
    OutputStyle.warmLine.setFill()
    let radius = min(rect.width, rect.height) / 2
    NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
  }
}
