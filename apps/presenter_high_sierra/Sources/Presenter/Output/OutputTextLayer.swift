import AppKit
import Core

public final class OutputTextLayer: OutputPieceLayer {
  public var fragment: Fragment? { didSet { if fragment != oldValue { refresh() } } }
  public var theme = ProjectionTheme() { didSet { if theme != oldValue { refresh() } } }
  public var textSize: OutputTextSize = .normal { didSet { if textSize != oldValue { refresh() } } }
  public var isShaded = false { didSet { if isShaded != oldValue { refresh() } } }

  public override func arrange(_ screen: CGSize) {
    guard let fragment = fragment, screen.width > 0, screen.height > 0 else {
      words.painter = nil
      shade.show(around: nil, screenHeight: screen.height)
      return
    }
    let pieces = OutputTextLayer.layout(fragment, theme: theme, textSize: textSize, screen: screen)
    shade.show(around: isShaded ? pieces.map { $0.frame }.reduce(CGRect.null) { $0.union($1) } : nil, screenHeight: screen.height)
    words.painter = { _ in pieces.forEach { $0.draw() } }
  }

  public static func layout(_ fragment: Fragment, theme: ProjectionTheme, textSize: OutputTextSize, screen: CGSize)
    -> [TextPiece]
  {
    let marginX = screen.width * OutputStyle.marginFactor
    let marginY = screen.height * OutputStyle.marginFactor
    let area = CGRect(x: marginX, y: marginY, width: screen.width - marginX * 2, height: screen.height - marginY * 2)
    let reference = [fragment.citation, fragment.attribution].compactMap { $0 }.joined(separator: " · ")
    let sizes = OutputTextSizes.largestThatFit(
      text: fragment.text, reference: reference, area: area.size, screenHeight: screen.height, theme: theme,
      textSize: textSize)
    let align = OutputStyle.alignOf(theme.placement)
    let textLook = OutputStyle.text(sizes.text, theme).with(alignment: align)
    let referenceLook = OutputStyle.text(sizes.reference, theme).with(alignment: align)
    let main = textLook.string(fragment.text)
    let cite = referenceLook.string(reference)
    let mainSize = blockSize(main, area.width)
    let citeSize = reference.isEmpty ? .zero : blockSize(cite, area.width)
    let gap = reference.isEmpty ? 0 : screen.height * OutputStyle.referenceGapFactor
    let blockWidth = max(mainSize.width, citeSize.width)
    let blockHeight = mainSize.height + gap + citeSize.height
    let top = area.minY + (area.height - blockHeight) / 2
    let left = theme.placement == .center ? area.minX + (area.width - blockWidth) / 2 : area.minX
    let lineLeft = { (width: CGFloat) in theme.placement == .center ? left + (blockWidth - width) / 2 : left }
    var pieces = [
      TextPiece(
        text: main, frame: CGRect(x: lineLeft(mainSize.width), y: top, width: mainSize.width, height: mainSize.height),
        shadows: textLook.shadows)
    ]
    if !reference.isEmpty {
      pieces.append(
        TextPiece(
          text: cite,
          frame: CGRect(x: lineLeft(citeSize.width), y: top + mainSize.height + gap, width: citeSize.width, height: citeSize.height),
          shadows: referenceLook.shadows))
    }
    return pieces
  }

  static func blockSize(_ text: NSAttributedString, _ width: CGFloat) -> CGSize {
    guard text.length > 0 else { return .zero }
    let bounds = text.boundingRect(
      with: NSSize(width: max(1, width), height: .greatestFiniteMagnitude), options: [.usesLineFragmentOrigin])
    return CGSize(width: min(width, ceil(bounds.width)), height: ceil(bounds.height))
  }
}
