import AppKit
import Core

public struct MotionPalette {
  public let background: [NSColor]
  public let first: NSColor
  public let second: NSColor

  public static func of(_ style: OutputBackgroundStyle) -> MotionPalette {
    switch style {
    case .purple: return MotionPalette(background: style.colors, first: NSColor(hex: 0xFFBA_8CFF), second: NSColor(hex: 0xFFFF_8CD6))
    case .night: return MotionPalette(background: style.colors, first: NSColor(hex: 0xFF45_A9DE), second: NSColor(hex: 0xFF4F_CBA9))
    case .sunset: return MotionPalette(background: style.colors, first: NSColor(hex: 0xFFFF_AA5A), second: NSColor(hex: 0xFFFF_6E82))
    }
  }

  public func at(_ position: CGFloat) -> NSColor { MotionPalette.mix(first, second, position) }

  public func towards(_ other: MotionPalette, _ progress: CGFloat) -> MotionPalette {
    MotionPalette(
      background: zip(background, other.background).map { MotionPalette.mix($0, $1, progress) },
      first: MotionPalette.mix(first, other.first, progress), second: MotionPalette.mix(second, other.second, progress))
  }

  static func mix(_ from: NSColor, _ to: NSColor, _ progress: CGFloat) -> NSColor {
    guard let start = from.usingColorSpace(.sRGB), let end = to.usingColorSpace(.sRGB) else { return to }
    let t = min(max(progress, 0), 1)
    return NSColor(
      srgbRed: start.redComponent + (end.redComponent - start.redComponent) * t,
      green: start.greenComponent + (end.greenComponent - start.greenComponent) * t,
      blue: start.blueComponent + (end.blueComponent - start.blueComponent) * t,
      alpha: start.alphaComponent + (end.alphaComponent - start.alphaComponent) * t)
  }
}

public protocol MotionScene {
  func marks(_ size: CGSize, _ beat: Double, _ palette: MotionPalette) -> [Mark]
}

public enum MotionMath {
  private static let rise = 0.18

  public static func levelAt(_ x: Double, _ index: Int, _ beat: Double) -> Double {
    let edge = abs(x * 2 - 1)
    let wave = 0.5 + 0.28 * sin(Double(index) * 1.7 + beat * .pi / 2) + 0.22 * sin(Double(index) * 0.63 - beat * .pi / 4)
    return (1 - 0.55 * edge) * wave * (0.6 + 0.4 * pulseAt(beat))
  }

  public static func pulseAt(_ beat: Double) -> Double {
    let moment = beat - floor(beat)
    return moment < rise ? sin(moment / rise * .pi / 2) : pow((1 - moment) / (1 - rise), 2)
  }
}

extension BackgroundMotion {
  public var label: String {
    switch self {
    case .bars: return "Barras"
    case .wave: return "Onda"
    case .circle: return "Círculo"
    case .mirror: return "Espejo"
    }
  }

  public var scene: MotionScene {
    switch self {
    case .bars: return BarsScene()
    case .wave: return WaveScene()
    case .circle: return CircleScene()
    case .mirror: return MirrorScene()
    }
  }
}

struct BarsScene: MotionScene {
  private static let bars = 36
  private static let floorShare: CGFloat = 0.88

  func marks(_ size: CGSize, _ beat: Double, _ palette: MotionPalette) -> [Mark] {
    var marks: [Mark] = []
    let slot = size.width / CGFloat(BarsScene.bars)
    let width = slot * 0.64
    let floor = size.height * BarsScene.floorShare
    for index in 0..<BarsScene.bars {
      let x = Double(index) / Double(BarsScene.bars - 1)
      let height = CGFloat(0.05 + 0.5 * MotionMath.levelAt(x, index, beat))
      let color = palette.at(CGFloat(abs(x * 2 - 1)))
      let bar = CGRect(x: CGFloat(index) * slot + slot * 0.18, y: floor - size.height * height, width: width, height: size.height * height)
      marks.append(.box(bar, colors: [color.withAlphaComponent(0.65), color.withAlphaComponent(0.18)], radius: width * 0.3, topOnly: true))
      let reflection = CGRect(x: bar.minX, y: floor + size.height * 0.006, width: width, height: size.height * min(height * 0.25, 0.1))
      marks.append(.fill(CGPath(rect: reflection, transform: nil), color.withAlphaComponent(0.1)))
    }
    return marks
  }
}

struct MirrorScene: MotionScene {
  private static let bars = 36
  private static let share: CGFloat = 0.5

  func marks(_ size: CGSize, _ beat: Double, _ palette: MotionPalette) -> [Mark] {
    let slot = size.width / CGFloat(MirrorScene.bars)
    return (0..<MirrorScene.bars).map { index in
      let x = Double(index) / Double(MirrorScene.bars - 1)
      let height = size.height * CGFloat(0.06 + 0.66 * MotionMath.levelAt(x, index, beat))
      let width = slot * MirrorScene.share
      let bar = CGRect(x: (CGFloat(index) + 0.5) * slot - width / 2, y: size.height / 2 - height / 2, width: width, height: height)
      let color = palette.at(CGFloat(abs(x * 2 - 1)))
      return .box(
        bar, colors: [color.withAlphaComponent(0.25), color.withAlphaComponent(0.65), color.withAlphaComponent(0.25)],
        radius: width / 2, topOnly: false)
    }
  }
}

struct CircleScene: MotionScene {
  private static let spokes = 72
  private static let turn = 2 * Double.pi

  func marks(_ size: CGSize, _ beat: Double, _ palette: MotionPalette) -> [Mark] {
    let center = CGPoint(x: size.width / 2, y: size.height / 2)
    let pulse = MotionMath.pulseAt(beat)
    var marks: [Mark] = [
      .glow(
        center: center, radius: size.height * CGFloat(0.5 + 0.08 * pulse),
        colors: [palette.first.withAlphaComponent(0.24), palette.first.withAlphaComponent(0)], stops: [0, 1])
    ]
    let start = size.height * CGFloat(0.21 + 0.012 * pulse)
    for index in 0..<CircleScene.spokes {
      let angle = Double(index) / Double(CircleScene.spokes) * CircleScene.turn
      let wave = 0.5 + 0.3 * sin(angle * 9 + beat * CircleScene.turn / 4) + 0.2 * sin(angle * 4 - beat * CircleScene.turn / 8)
      let end = start + size.height * CGFloat(0.03 + 0.2 * wave * (0.6 + 0.4 * pulse))
      let dx = CGFloat(cos(angle))
      let dy = CGFloat(sin(angle))
      marks.append(
        .line(
          CGPoint(x: center.x + dx * start, y: center.y + dy * start), CGPoint(x: center.x + dx * end, y: center.y + dy * end),
          palette.at(CGFloat((1 - cos(angle)) / 2)).withAlphaComponent(0.62), width: size.height * 0.009))
    }
    return marks
  }
}

struct WaveScene: MotionScene {
  private static let segments = 160
  private static let turn = 2 * Double.pi
  private static let lines: [(delay: Double, width: CGFloat, alpha: CGFloat)] = [(0, 0.008, 0.7), (0.5, 0.005, 0.35), (1, 0.004, 0.2)]

  func marks(_ size: CGSize, _ beat: Double, _ palette: MotionPalette) -> [Mark] {
    let reach = size.height * CGFloat(0.17 + 0.1 * MotionMath.pulseAt(beat))
    return WaveScene.lines.enumerated().reversed().map { index, line in
      let path = CGMutablePath()
      for step in 0...WaveScene.segments {
        let x = Double(step) / Double(WaveScene.segments)
        let y = size.height / 2 - reach * CGFloat(heightAt(x, beat - line.delay))
        if step == 0 { path.move(to: CGPoint(x: 0, y: y)) } else { path.addLine(to: CGPoint(x: CGFloat(x) * size.width, y: y)) }
      }
      return .shape(
        path, fill: nil, stroke: palette.at(CGFloat(index) / CGFloat(WaveScene.lines.count - 1)).withAlphaComponent(line.alpha),
        width: size.height * line.width, round: false)
    }
  }

  private func heightAt(_ x: Double, _ beat: Double) -> Double {
    pow(sin(x * .pi), 1.4)
      * (0.5 * sin(x * WaveScene.turn * 5 + beat * WaveScene.turn / 4) + 0.35 * sin(x * WaveScene.turn * 9 - beat * WaveScene.turn / 8)
        + 0.25 * sin(x * WaveScene.turn * 2 + beat * WaveScene.turn / 16))
  }
}
