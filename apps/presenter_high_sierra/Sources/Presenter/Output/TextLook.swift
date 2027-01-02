import AppKit

public struct TextShadow {
  public let color: NSColor
  public let offset: CGFloat
  public let blur: CGFloat
}

public struct TextLook {
  public var font: NSFont
  public var color: NSColor
  public var lineHeight: CGFloat
  public var shadows: [TextShadow] = []
  public var kern: CGFloat = 0
  public var alignment: NSTextAlignment = .left

  public init(font: NSFont, color: NSColor, lineHeight: CGFloat, shadows: [TextShadow] = []) {
    self.font = font
    self.color = color
    self.lineHeight = lineHeight
    self.shadows = shadows
  }

  public func with(
    color: NSColor? = nil, shadows: [TextShadow]? = nil, alignment: NSTextAlignment? = nil, kern: CGFloat? = nil
  ) -> TextLook {
    var copy = self
    if let color = color { copy.color = color }
    if let shadows = shadows { copy.shadows = shadows }
    if let alignment = alignment { copy.alignment = alignment }
    if let kern = kern { copy.kern = kern }
    return copy
  }

  public var paragraph: NSParagraphStyle {
    let style = NSMutableParagraphStyle()
    let height = font.pointSize * lineHeight
    style.minimumLineHeight = height
    style.maximumLineHeight = height
    style.alignment = alignment
    style.lineBreakMode = .byWordWrapping
    return style
  }

  public var baselineOffset: CGFloat {
    let natural = font.ascender - font.descender
    let extra = font.pointSize * lineHeight - natural
    return natural > 0 ? extra * -font.descender / natural : 0
  }

  public var attributes: [NSAttributedString.Key: Any] {
    [.font: font, .foregroundColor: color, .paragraphStyle: paragraph, .baselineOffset: baselineOffset, .kern: kern]
  }

  public func string(_ text: String) -> NSAttributedString { NSAttributedString(string: text, attributes: attributes) }
}

public enum TextMeasure {
  private static let wordBreaks = CharacterSet.whitespacesAndNewlines

  public static func height(_ text: NSAttributedString, width: CGFloat) -> CGFloat {
    guard text.length > 0 else { return 0 }
    let bounds = text.boundingRect(
      with: NSSize(width: max(1, width), height: .greatestFiniteMagnitude), options: [.usesLineFragmentOrigin])
    return ceil(bounds.height)
  }

  public static func lineWidth(_ text: NSAttributedString) -> CGFloat {
    guard text.length > 0 else { return 0 }
    let lines = text.string.components(separatedBy: .newlines)
    var widest: CGFloat = 0
    var location = 0
    for line in lines {
      let length = (line as NSString).length
      if length > 0 {
        let part = text.attributedSubstring(from: NSRange(location: location, length: length))
        widest = max(widest, part.size().width)
      }
      location += length + 1
    }
    return ceil(widest)
  }

  public static func longestWord(_ text: NSAttributedString) -> CGFloat {
    let string = text.string as NSString
    var widest: CGFloat = 0
    var start = 0
    let length = string.length
    var index = 0
    while index <= length {
      let isBreak =
        index == length
        || string.rangeOfCharacter(from: wordBreaks, options: [], range: NSRange(location: index, length: 1)).location
          != NSNotFound
      if isBreak {
        if index > start {
          widest = max(widest, text.attributedSubstring(from: NSRange(location: start, length: index - start)).size().width)
        }
        start = index + 1
      }
      index += 1
    }
    return ceil(widest)
  }

  public static func block(_ text: NSAttributedString, width: CGFloat) -> CGSize {
    CGSize(width: longestWord(text), height: height(text, width: width))
  }
}
