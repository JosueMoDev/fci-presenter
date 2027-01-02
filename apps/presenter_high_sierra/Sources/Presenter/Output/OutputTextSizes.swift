import AppKit
import Core

public struct OutputTextSizes: Equatable {
  private static let factorPrecision: CGFloat = 0.001
  private static let precision: CGFloat = 0.1

  public let text: CGFloat
  public let reference: CGFloat

  public static func largestThatFit(
    text: String, reference: String, area: CGSize, screenHeight: CGFloat, theme: ProjectionTheme = ProjectionTheme(),
    textSize: OutputTextSize = .normal
  ) -> OutputTextSizes {
    let sizesFor = { (size: CGFloat) in
      OutputTextSizes(
        text: size,
        reference: min(
          size * OutputStyle.referenceToTextRatio,
          screenHeight * OutputStyle.maxReferenceLineHeightFactor / OutputStyle.lineHeight))
    }
    let gap = reference.isEmpty ? 0 : screenHeight * OutputStyle.referenceGapFactor
    let fits = { (sizes: OutputTextSizes) -> Bool in
      let textBlock = measure(text, sizes.text, area.width, theme)
      let referenceBlock = reference.isEmpty ? .zero : measure(reference, sizes.reference, area.width, theme)
      return textBlock.width <= area.width && referenceBlock.width <= area.width
        && textBlock.height + gap + referenceBlock.height <= area.height
    }
    let largest = sizesFor(
      screenHeight * OutputStyle.maxLineHeightFactor * OutputStyle.scaleOf(theme.scale) / OutputStyle.lineHeight)
    let normal =
      fits(largest)
      ? largest
      : sizesFor(largestBetween({ fits(sizesFor($0)) }, from: 0, to: largest.text, precision: precision))
    let factor = CGFloat(textSize.factor)
    let resized = normal.times(factor)
    if factor <= 1 || fits(resized) { return resized }
    return normal.times(
      largestBetween({ fits(normal.times($0)) }, from: 1, to: factor, precision: factorPrecision))
  }

  public static func measure(_ text: String, _ fontSize: CGFloat, _ maxWidth: CGFloat, _ theme: ProjectionTheme) -> CGSize {
    let look = OutputStyle.text(fontSize, theme).with(alignment: OutputStyle.alignOf(theme.placement))
    return TextMeasure.block(look.string(text), width: maxWidth)
  }

  private func times(_ factor: CGFloat) -> OutputTextSizes {
    OutputTextSizes(text: text * factor, reference: reference * factor)
  }
}
