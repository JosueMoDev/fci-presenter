import AppKit
import Core

public func styledString(_ text: StyledText, _ look: TextLook, highlight: NSColor) -> NSAttributedString {
  let result = NSMutableAttributedString()
  for run in text.runs {
    var attributes = look.attributes
    var font = look.font
    if run.formats.contains(.bold) { font = NSFontManager.shared.convert(font, toHaveTrait: .boldFontMask) }
    if run.formats.contains(.italic) { font = NSFontManager.shared.convert(font, toHaveTrait: .italicFontMask) }
    attributes[.font] = font
    if run.formats.contains(.highlight) { attributes[.foregroundColor] = highlight }
    result.append(NSAttributedString(string: run.text, attributes: attributes))
  }
  return result
}
