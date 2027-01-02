import AppKit
import Core

public enum CardLine { case between, left, right, aroundName }

public struct CardShade {
  public let start: CGPoint
  public let end: CGPoint
  public let stops: [CGFloat]
  public let colors: [NSColor]
}

public struct CardStyle {
  private static let dark = NSColor(hex: 0xEB08_050C)
  private static let half = NSColor(hex: 0x9E08_050C)
  private static let sideDark = NSColor(hex: 0xE008_050C)
  private static let sideHalf = NSColor(hex: 0x8508_050C)
  private static let clear = NSColor(hex: 0x0008_050C)
  private static let margin: CGFloat = 0.06
  private static let marginWithLine: CGFloat = 0.07

  public let line: CardLine
  public let shade: CardShade
  public let alignment: CGPoint
  public let edge: CGFloat
  public let margin: CGFloat
  public let topic: CGFloat
  public let preacher: CGFloat
  public let preacherWeight: NSFont.Weight

  private static let fromBottom = CardShade(
    start: CGPoint(x: 0, y: 1), end: CGPoint(x: 0, y: -1), stops: [0, 0.34, 0.75], colors: [dark, half, clear])

  public static func of(_ design: CardDesign) -> CardStyle {
    switch design {
    case .classic:
      return CardStyle(
        line: .between,
        shade: CardShade(start: CGPoint(x: 0, y: 1), end: CGPoint(x: 0, y: -1), stops: [0, 0.32, 0.72], colors: [dark, half, clear]),
        alignment: CGPoint(x: 0, y: 1), edge: 0.052, margin: margin, topic: 0.08, preacher: 0.039, preacherWeight: .medium)
    case .side:
      return CardStyle(
        line: .left,
        shade: CardShade(start: CGPoint(x: -1, y: 1), end: CGPoint(x: 0.771, y: 0.219), stops: [0, 0.48, 1], colors: [sideDark, sideHalf, clear]),
        alignment: CGPoint(x: -1, y: 1), edge: 0.06, margin: marginWithLine, topic: 0.1, preacher: 0.04, preacherWeight: .regular)
    case .corner:
      return CardStyle(
        line: .between, shade: fromBottom, alignment: CGPoint(x: -1, y: 1), edge: 0.056, margin: margin, topic: 0.1,
        preacher: 0.04, preacherWeight: .medium)
    case .right:
      return CardStyle(
        line: .right,
        shade: CardShade(
          start: CGPoint(x: 1, y: 1), end: CGPoint(x: -0.754, y: 0.226), stops: [0, 0.54, 1],
          colors: [sideDark, NSColor(hex: 0x7D08_050C), clear]),
        alignment: CGPoint(x: 1, y: 1), edge: 0.06, margin: marginWithLine, topic: 0.1, preacher: 0.04, preacherWeight: .medium)
    case .twoLines:
      return CardStyle(
        line: .aroundName, shade: fromBottom, alignment: CGPoint(x: 0, y: 1), edge: 0.056, margin: margin, topic: 0.1,
        preacher: 0.04, preacherWeight: .medium)
    case .top:
      return CardStyle(
        line: .between,
        shade: CardShade(start: CGPoint(x: 0, y: -1), end: CGPoint(x: 0, y: 1), stops: [0, 0.34, 0.75], colors: [dark, half, clear]),
        alignment: CGPoint(x: 0, y: -1), edge: 0.051, margin: margin, topic: 0.1, preacher: 0.04, preacherWeight: .medium)
    }
  }

  public var textAlign: NSTextAlignment {
    alignment.x < 0 ? .left : (alignment.x > 0 ? .right : .center)
  }

  public static func topicLook(_ size: CGFloat) -> TextLook {
    var look = TextLook(font: .systemFont(ofSize: size, weight: .bold), color: .white, lineHeight: 1.12)
    look.kern = size * -0.02
    return look
  }

  public static func preacherLook(_ size: CGFloat, _ weight: NSFont.Weight) -> TextLook {
    TextLook(font: .systemFont(ofSize: size, weight: weight), color: NSColor(hex: 0xFFFF_E2BD), lineHeight: 1.2)
  }
}

public struct OutputCardSizes {
  private static let maxPreacherShare: CGFloat = 0.35

  public let topic: CGFloat
  public let preacher: CGFloat

  public static func largestThatFit(
    topic: String, preacher: String, style: CardStyle, area: CGSize, preacherWidth: CGFloat, separation: CGFloat,
    unit: CGFloat, textSize: OutputTextSize
  ) -> OutputCardSizes {
    let factor = CGFloat(textSize.factor)
    let name = largestThat(
      { fits(preacher, CardStyle.preacherLook($0, style.preacherWeight), CGSize(width: preacherWidth, height: area.height * maxPreacherShare)) },
      wanted: unit * style.preacher * factor)
    let left = area.height - separation - heightOf(preacher, CardStyle.preacherLook(name, style.preacherWeight), preacherWidth)
    let topicSize = largestThat(
      { fits(topic, CardStyle.topicLook($0), CGSize(width: area.width, height: left)) },
      wanted: unit * style.topic * shareFor((topic as NSString).length) * factor)
    return OutputCardSizes(topic: topicSize, preacher: name)
  }

  private static func shareFor(_ length: Int) -> CGFloat {
    switch length {
    case ...16: return 1
    case ...26: return 0.84
    case ...42: return 0.68
    case ...64: return 0.55
    default: return 0.45
    }
  }

  static func heightOf(_ text: String, _ look: TextLook, _ width: CGFloat) -> CGFloat {
    text.isEmpty ? 0 : TextMeasure.height(look.string(text), width: width)
  }

  private static func fits(_ text: String, _ look: TextLook, _ area: CGSize) -> Bool {
    if text.isEmpty { return true }
    let written = look.string(text)
    return TextMeasure.longestWord(written) <= area.width && TextMeasure.height(written, width: area.width) <= area.height
  }
}
