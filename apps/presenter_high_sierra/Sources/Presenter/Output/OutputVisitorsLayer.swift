import AppKit
import Core
import QuartzCore

public struct VisitorsSizes {
  private static let nameLineFactor: CGFloat = 0.2
  private static let closingLineFactor: CGFloat = 0.25
  private static let messageRatio: CGFloat = 0.7
  private static let minMessageFactor: CGFloat = 0.055
  private static let rowGapRatio: CGFloat = 0.25
  private static let separationFactor: CGFloat = 0.07
  private static let wrappedLines: CGFloat = 1.5
  private static let precision: CGFloat = 0.5

  public let name: CGFloat
  public let message: CGFloat
  public let screen: CGSize

  public static func largestThatFit(message: String, names: [String], screen: CGSize, theme: ProjectionTheme, textSize: OutputTextSize)
    -> VisitorsSizes
  {
    let sizesFor = { (size: CGFloat) in
      VisitorsSizes(name: size, message: names.isEmpty ? size : messageBeside(size, screen), screen: screen)
    }
    let factor = CGFloat(textSize.factor)
    let largest =
      screen.height * (names.isEmpty ? closingLineFactor : nameLineFactor) * OutputStyle.scaleOf(theme.scale) * max(1, factor)
      / OutputStyle.lineHeight
    let fitting =
      sizesFor(largest).fits(message, names, theme)
      ? largest : largestBetween({ sizesFor($0).fits(message, names, theme) }, from: 0, to: largest, precision: precision)
    return sizesFor(fitting * min(1, factor))
  }

  public var marginX: CGFloat { screen.width * OutputStyle.marginFactor }
  public var marginY: CGFloat { screen.height * OutputStyle.marginFactor }
  public var area: CGSize { CGSize(width: screen.width - marginX * 2, height: screen.height - marginY * 2) }
  public var rowGap: CGFloat { name * VisitorsSizes.rowGapRatio }
  public var separation: CGFloat { screen.height * VisitorsSizes.separationFactor }

  private static func messageBeside(_ name: CGFloat, _ screen: CGSize) -> CGFloat {
    min(max(name * messageRatio, screen.height * minMessageFactor), screen.height * OutputStyle.maxLineHeightFactor / OutputStyle.lineHeight)
  }

  private func fits(_ text: String, _ names: [String], _ theme: ProjectionTheme) -> Bool {
    let title = OutputTextSizes.measure(text, message, area.width, theme)
    if title.width > area.width { return false }
    var height = title.height + separation
    for (index, written) in names.enumerated() {
      let line = OutputTextSizes.measure(written, name, area.width, theme)
      let isWrapped = line.height > name * OutputStyle.lineHeight * VisitorsSizes.wrappedLines
      if isWrapped || line.width > area.width { return false }
      height += line.height + (index == 0 ? 0 : rowGap)
    }
    return height <= area.height
  }
}

public final class OutputVisitorsLayer: OutputPieceLayer {
  public static let fadeDuration: CFTimeInterval = 0.7
  public static let maxDelay: CFTimeInterval = 1
  private static let step: CFTimeInterval = 0.25
  private static let lineWidthFactor: CGFloat = 0.25
  private static let lineHeightFactor: CGFloat = 0.005

  public private(set) var fragment: Fragment?
  public var theme = ProjectionTheme() { didSet { if theme != oldValue { refresh() } } }
  public var textSize: OutputTextSize = .normal { didSet { if textSize != oldValue { refresh() } } }
  public var isShaded = false { didSet { if isShaded != oldValue { refresh() } } }
  private var nameLayers: [PaintedLayer] = []
  private var arrivedAt: CFTimeInterval?

  public func show(_ next: Fragment, isAnimated: Bool) {
    guard next != fragment else { return }
    fragment = next
    arrivedAt = isAnimated ? CACurrentMediaTime() : nil
    nameLayers.forEach { $0.removeFromSuperlayer() }
    nameLayers = next.names.map { _ in
      let layer = PaintedLayer()
      layer.contentsScale = contentsScale
      addSublayer(layer)
      return layer
    }
    refresh()
    if isAnimated { animateArrival() }
  }

  public override var contentsScale: CGFloat {
    didSet { nameLayers.forEach { $0.contentsScale = contentsScale } }
  }

  public override func arrange(_ screen: CGSize) {
    guard let fragment = fragment, screen.width > 0, screen.height > 0 else {
      words.painter = nil
      return
    }
    let sizes = VisitorsSizes.largestThatFit(
      message: fragment.text, names: fragment.names, screen: screen, theme: theme, textSize: textSize)
    let messageLook = OutputStyle.text(sizes.message, theme).with(alignment: .center)
    let nameLook = OutputStyle.text(sizes.name, theme).with(alignment: .center)
    let message = messageLook.string(fragment.text)
    let messageSize = OutputTextLayer.blockSize(message, sizes.area.width)
    let names = fragment.names.map { nameLook.string($0) }
    let nameSizes = names.map { OutputTextLayer.blockSize($0, sizes.area.width) }
    let total =
      messageSize.height + sizes.separation + nameSizes.map { $0.height }.reduce(0, +)
      + sizes.rowGap * CGFloat(max(0, names.count - 1))
    let widest = max(messageSize.width, nameSizes.map { $0.width }.max() ?? 0)
    var y = (screen.height - total) / 2
    let messageFrame = CGRect(x: (screen.width - messageSize.width) / 2, y: y, width: messageSize.width, height: messageSize.height)
    y += messageSize.height
    let ruleHeight = screen.height * OutputVisitorsLayer.lineHeightFactor
    let ruleWidth = screen.height * OutputVisitorsLayer.lineWidthFactor
    let rule = CGRect(x: (screen.width - ruleWidth) / 2, y: y + (sizes.separation - ruleHeight) / 2, width: ruleWidth, height: ruleHeight)
    y += sizes.separation
    shade.show(
      around: isShaded ? CGRect(x: (screen.width - widest) / 2, y: (screen.height - total) / 2, width: widest, height: total) : nil,
      screenHeight: screen.height)
    words.painter = { _ in
      TextPainter.draw(message, in: messageFrame, shadows: messageLook.shadows)
      OutputStyle.warmLine.setFill()
      NSBezierPath(roundedRect: rule, xRadius: ruleHeight / 2, yRadius: ruleHeight / 2).fill()
    }
    for (index, layer) in nameLayers.enumerated() where index < names.count {
      if index > 0 { y += sizes.rowGap }
      let size = nameSizes[index]
      layer.frame = CGRect(x: 0, y: y, width: screen.width, height: size.height)
      let text = names[index]
      let frame = CGRect(x: (screen.width - size.width) / 2, y: 0, width: size.width, height: size.height)
      layer.painter = { _ in TextPainter.draw(text, in: frame, shadows: nameLook.shadows) }
      y += size.height
    }
  }

  private func animateArrival() {
    let count = nameLayers.count
    guard count > 0 else { return }
    let delay = min(OutputVisitorsLayer.step * Double(count), OutputVisitorsLayer.maxDelay)
    let now = CACurrentMediaTime()
    for (index, layer) in nameLayers.enumerated() {
      let fade = CABasicAnimation(keyPath: "opacity")
      fade.fromValue = 0
      fade.toValue = 1
      fade.duration = OutputVisitorsLayer.fadeDuration
      fade.beginTime = now + delay * Double(index) / Double(count)
      fade.fillMode = .backwards
      fade.timingFunction = CAMediaTimingFunction(name: .easeOut)
      layer.add(fade, forKey: "arrival")
    }
  }
}
