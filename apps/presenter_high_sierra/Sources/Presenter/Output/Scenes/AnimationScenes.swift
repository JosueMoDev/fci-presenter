import AppKit
import Core

public protocol AnimationScene {
  func marks(_ size: CGSize, _ seconds: Double) -> [Mark]
}

public struct DriftingPiece {
  private static let margin = 0.12
  private static let swayPace = 1.4

  let x: Double
  let start: Double
  let speed: Double
  let size: Double
  let sway: Double
  let spin: Double
  let phase: Double
  let variant: Int

  func positionAt(_ seconds: Double, isRising: Bool) -> CGPoint? {
    let travelled = seconds * speed - start
    if travelled < 0 { return nil }
    let fallen = travelled.truncatingRemainder(dividingBy: 1) * (1 + DriftingPiece.margin * 2) - DriftingPiece.margin
    return CGPoint(x: x + sin(seconds * DriftingPiece.swayPace + phase) * sway, y: isRising ? 1 - fallen : fallen)
  }

  func swingAt(_ seconds: Double) -> CGFloat { CGFloat(sin(phase + seconds * spin)) }
  func turnAt(_ seconds: Double) -> CGFloat { CGFloat(phase + seconds * spin * 0.5) }
  func flipAt(_ seconds: Double) -> CGFloat { CGFloat(cos(phase + seconds * spin)) }
  func pick<T>(_ options: [T]) -> T { options[variant % options.count] }
}

public typealias Span = (from: Double, to: Double)

public struct PieceMark {
  let path: CGPath
  let fill: NSColor?
  let stroke: NSColor?
  let width: CGFloat

  static func fill(_ path: CGPath, _ color: NSColor) -> PieceMark { PieceMark(path: path, fill: color, stroke: nil, width: 0) }
  static func stroke(_ path: CGPath, _ color: NSColor, _ width: CGFloat) -> PieceMark { PieceMark(path: path, fill: nil, stroke: color, width: width) }
}

public struct DriftingScene: AnimationScene {
  private static let seed = 7
  private static let variants = 420

  let pieces: [DriftingPiece]
  let isRising: Bool
  let paintPiece: (DriftingPiece, Double) -> (CGAffineTransform, [PieceMark])

  init(count: Int, speed: Span, size: Span, sway: Span, spin: Span, isRising: Bool = false,
       paintPiece: @escaping (DriftingPiece, Double) -> (CGAffineTransform, [PieceMark])) {
    var random = SeededRandom(DriftingScene.seed)
    let within = { (span: Span, random: inout SeededRandom) in span.from + random.nextDouble() * (span.to - span.from) }
    var scattered: [DriftingPiece] = []
    for index in 0..<count {
      let x = (Double(index) + random.nextDouble()) / Double(count)
      let start = random.nextDouble()
      let pieceSpeed = within(speed, &random)
      let pieceSize = within(size, &random)
      let pieceSway = within(sway, &random)
      let pieceSpin = within(spin, &random)
      let phase = random.nextDouble() * 2 * .pi
      let variant = random.nextInt(DriftingScene.variants)
      scattered.append(
        DriftingPiece(x: x, start: start, speed: pieceSpeed, size: pieceSize, sway: pieceSway, spin: pieceSpin, phase: phase, variant: variant))
    }
    pieces = scattered
    self.isRising = isRising
    self.paintPiece = paintPiece
  }

  public func marks(_ size: CGSize, _ seconds: Double) -> [Mark] {
    var marks: [Mark] = []
    for piece in pieces {
      guard let position = piece.positionAt(seconds, isRising: isRising) else { continue }
      let scale = CGFloat(piece.size) * size.height
      let place = CGAffineTransform(translationX: position.x * size.width, y: position.y * size.height).scaledBy(x: scale, y: scale)
      let (local, parts) = paintPiece(piece, seconds)
      let transform = local.concatenating(place)
      for part in parts {
        marks.append(.shape(part.path.transformed(transform), fill: part.fill, stroke: part.stroke, width: part.width * scale, round: true))
      }
    }
    return marks
  }
}

extension OccasionAnimation {
  public var label: String {
    switch self {
    case .confetti: return "Confeti"
    case .snow: return "Nieve"
    case .hearts: return "Corazones"
    case .flowers: return "Flores"
    case .ties: return "Corbatas"
    case .applause: return "Aplausos"
    case .balloons: return "Globos"
    case .fireworks: return "Fuegos artificiales"
    case .stars: return "Estrellas"
    case .softLights: return "Luces suaves"
    case .blueAndWhite: return "Azul y blanco"
    }
  }

  public var occasion: String {
    switch self {
    case .confetti: return "Cumpleaños"
    case .snow: return "Navidad"
    case .hearts: return "San Valentín"
    case .flowers: return "Día de la Madre"
    case .ties: return "Día del Padre"
    case .applause: return "Reconocimientos"
    case .balloons: return "Aniversarios"
    case .fireworks: return "Año Nuevo"
    case .stars: return "Niños y jóvenes"
    case .softLights: return "Alabanza"
    case .blueAndWhite: return "Independencia"
    }
  }

  public func createScene() -> AnimationScene {
    switch self {
    case .confetti: return Scenes.confetti()
    case .snow: return Scenes.snow()
    case .hearts: return Scenes.hearts()
    case .flowers: return Scenes.flowers()
    case .ties: return Scenes.ties()
    case .applause: return Scenes.applause()
    case .balloons: return Scenes.balloons()
    case .fireworks: return FireworksScene()
    case .stars: return Scenes.stars()
    case .softLights: return SoftLightsScene()
    case .blueAndWhite: return Scenes.blueAndWhite()
    }
  }
}

func polygon(_ points: [CGPoint], closed: Bool = true) -> CGPath {
  let path = CGMutablePath()
  path.addLines(between: points)
  if closed { path.closeSubpath() }
  return path
}

func oval(_ rect: CGRect) -> CGPath { CGPath(ellipseIn: rect, transform: nil) }

func direction(_ angle: CGFloat, _ distance: CGFloat) -> CGPoint { CGPoint(x: cos(angle) * distance, y: sin(angle) * distance) }

enum Scenes {
  static func confetti() -> DriftingScene {
    let colors = [0xFFFF_D23F, 0xFFFF_5D8F, 0xFF4D_A3FF, 0xFF3C_CFA4, 0xFFFF_8C42, 0xFFB3_88FF, 0xFFFF_FFFF].map { NSColor(hex: UInt32($0)) }
    let strip = CGPath(rect: CGRect(x: -0.85, y: -0.5, width: 1.7, height: 1), transform: nil)
    let square = CGPath(rect: CGRect(x: -0.5, y: -0.5, width: 1, height: 1), transform: nil)
    let dot = oval(CGRect(x: -0.5, y: -0.5, width: 1, height: 1))
    return DriftingScene(count: 110, speed: (0.09, 0.21), size: (0.014, 0.028), sway: (0.008, 0.03), spin: (1.2, 3.8)) { piece, seconds in
      let transform = CGAffineTransform(scaleX: 1, y: piece.flipAt(seconds)).concatenating(CGAffineTransform(rotationAngle: piece.turnAt(seconds)))
      let shape = [strip, square, dot][piece.variant % 3]
      return (transform, [.fill(shape, piece.pick(colors))])
    }
  }

  static func snow() -> DriftingScene {
    let flake = CGMutablePath()
    for arm in 0..<6 {
      let angle = CGFloat(arm) * 2 * .pi / 6
      let fork = direction(angle, 0.28)
      flake.move(to: .zero)
      flake.addLine(to: direction(angle, 0.5))
      flake.move(to: fork)
      flake.addLine(to: direction(angle + 0.38, 0.44))
      flake.move(to: fork)
      flake.addLine(to: direction(angle - 0.38, 0.44))
    }
    let snowball = oval(CGRect(x: -0.3, y: -0.3, width: 0.6, height: 0.6))
    return DriftingScene(count: 90, speed: (0.05, 0.12), size: (0.012, 0.05), sway: (0.01, 0.035), spin: (0.2, 0.8)) { piece, seconds in
      if piece.size < 0.026 { return (.identity, [.fill(snowball, NSColor(hex: 0xCCFF_FFFF))]) }
      return (CGAffineTransform(rotationAngle: piece.turnAt(seconds)), [.stroke(flake, NSColor(hex: 0xE6E8_F4FF), 0.07)])
    }
  }

  static func hearts() -> DriftingScene {
    let colors = [0xFFFF_4D6D, 0xFFFF_8FA3, 0xFFE6_3462, 0xFFFF_B3C6].map { NSColor(hex: UInt32($0)) }
    let heart = CGMutablePath()
    heart.move(to: CGPoint(x: 0, y: 0.46))
    heart.addCurve(to: CGPoint(x: -0.2, y: -0.46), control1: CGPoint(x: -0.75, y: -0.02), control2: CGPoint(x: -0.46, y: -0.5))
    heart.addCurve(to: CGPoint(x: 0, y: -0.28), control1: CGPoint(x: -0.08, y: -0.45), control2: CGPoint(x: -0.02, y: -0.36))
    heart.addCurve(to: CGPoint(x: 0.2, y: -0.46), control1: CGPoint(x: 0.02, y: -0.36), control2: CGPoint(x: 0.08, y: -0.45))
    heart.addCurve(to: CGPoint(x: 0, y: 0.46), control1: CGPoint(x: 0.46, y: -0.5), control2: CGPoint(x: 0.75, y: -0.02))
    heart.closeSubpath()
    let shine = oval(CGRect(x: -0.29, y: -0.33, width: 0.14, height: 0.14))
    return DriftingScene(count: 42, speed: (0.07, 0.15), size: (0.03, 0.085), sway: (0.01, 0.03), spin: (1, 2.2), isRising: true) { piece, seconds in
      let beat = 1 + piece.flipAt(seconds * 2) * 0.08
      let transform = CGAffineTransform(scaleX: beat, y: beat).concatenating(CGAffineTransform(rotationAngle: piece.swingAt(seconds) * 0.25))
      return (transform, [.fill(heart, piece.pick(colors)), .fill(shine, NSColor(hex: 0x66FF_FFFF))])
    }
  }

  static func flowers() -> DriftingScene {
    let colors = [0xFFFF_9EBB, 0xFFFF_FFFF, 0xFFFF_C857, 0xFFD9_A5F5, 0xFFFF_7A8A].map { NSColor(hex: UInt32($0)) }
    let petal = oval(CGRect(x: -0.15, y: -0.5, width: 0.3, height: 0.44))
    let bloom = CGMutablePath()
    for index in 0..<5 { bloom.addPath(petal, transform: CGAffineTransform(rotationAngle: CGFloat(index) * 2 * .pi / 5)) }
    let center = oval(CGRect(x: -0.12, y: -0.12, width: 0.24, height: 0.24))
    return DriftingScene(count: 46, speed: (0.06, 0.13), size: (0.035, 0.085), sway: (0.015, 0.04), spin: (0.4, 1.4)) { piece, seconds in
      let turn = CGAffineTransform(rotationAngle: piece.turnAt(seconds))
      let color = piece.pick(colors)
      if piece.variant % 3 == 0 {
        return (CGAffineTransform(scaleX: 1, y: piece.flipAt(seconds)).concatenating(turn), [.fill(petal, color)])
      }
      return (turn, [.fill(bloom, color), .fill(center, NSColor(hex: 0xFFE8_932F))])
    }
  }

  static func ties() -> DriftingScene {
    let colors: [(NSColor, NSColor)] = [
      (NSColor(hex: 0xFF2F_6FDE), NSColor(hex: 0xFFBF_D6FF)), (NSColor(hex: 0xFFD6_3B4B), NSColor(hex: 0xFFFF_D0D4)),
      (NSColor(hex: 0xFF1F_9E7A), NSColor(hex: 0xFFC4_F2E3)), (NSColor(hex: 0xFFF0_A32F), NSColor(hex: 0xFFFF_F0CF)),
    ]
    let knot = polygon([CGPoint(x: -0.1, y: -0.5), CGPoint(x: 0.1, y: -0.5), CGPoint(x: 0.06, y: -0.33), CGPoint(x: -0.06, y: -0.33)])
    let bladePoints = [CGPoint(x: -0.06, y: -0.31), CGPoint(x: 0.06, y: -0.31), CGPoint(x: 0.15, y: 0.36), CGPoint(x: 0, y: 0.5), CGPoint(x: -0.15, y: 0.36)]
    let blade = polygon(bladePoints)
    let stripes = CGMutablePath()
    for top in [-0.22, -0.02, 0.18] as [CGFloat] {
      let band = [CGPoint(x: -0.2, y: top + 0.12), CGPoint(x: 0.2, y: top), CGPoint(x: 0.2, y: top + 0.06), CGPoint(x: -0.2, y: top + 0.18)]
      stripes.addPath(polygon(clip(band, to: bladePoints)))
    }
    return DriftingScene(count: 26, speed: (0.07, 0.14), size: (0.09, 0.15), sway: (0.008, 0.025), spin: (0.8, 1.6)) { piece, seconds in
      let (cloth, stripe) = piece.pick(colors)
      return (CGAffineTransform(rotationAngle: piece.swingAt(seconds) * 0.35), [.fill(blade, cloth), .fill(knot, cloth), .fill(stripes, stripe)])
    }
  }

  static func balloons() -> DriftingScene {
    let colors = [0xFFFF_5470, 0xFF3E_9BFF, 0xFFFF_C93C, 0xFF35_C48D, 0xFFA9_78F5, 0xFFFF_8E3C].map { NSColor(hex: UInt32($0)) }
    let body = oval(CGRect(x: -0.24, y: -0.5, width: 0.48, height: 0.58))
    let knot = polygon([CGPoint(x: 0, y: 0.05), CGPoint(x: 0.045, y: 0.13), CGPoint(x: -0.045, y: 0.13)])
    let string = CGMutablePath()
    string.move(to: CGPoint(x: 0, y: 0.13))
    string.addCurve(to: CGPoint(x: 0, y: 0.5), control1: CGPoint(x: 0.07, y: 0.24), control2: CGPoint(x: -0.07, y: 0.36))
    let shine = oval(CGRect(x: -0.15, y: -0.41, width: 0.1, height: 0.18))
    return DriftingScene(count: 26, speed: (0.06, 0.13), size: (0.13, 0.22), sway: (0.008, 0.025), spin: (0.8, 1.5), isRising: true) { piece, seconds in
      let color = piece.pick(colors)
      return (
        CGAffineTransform(rotationAngle: piece.swingAt(seconds) * 0.12),
        [.stroke(string, NSColor(hex: 0xB3FF_FFFF), 0.012), .fill(knot, color), .fill(body, color), .fill(shine, NSColor(hex: 0x66FF_FFFF))]
      )
    }
  }

  static func stars() -> DriftingScene {
    let colors = [0xFFFF_D84D, 0xFFFF_B627, 0xFF7F_D6FF, 0xFFFF_9BD2].map { NSColor(hex: UInt32($0)) }
    let star = polygon((0..<10).map { corner in direction(CGFloat(corner) * .pi / 5 - .pi / 2, corner % 2 == 0 ? 0.5 : 0.22) })
    return DriftingScene(count: 56, speed: (0.05, 0.12), size: (0.025, 0.085), sway: (0.006, 0.02), spin: (0.6, 1.6)) { piece, seconds in
      let twinkle = 1 - 0.18 + piece.swingAt(seconds * 3) * 0.18
      let transform = CGAffineTransform(scaleX: twinkle, y: twinkle).concatenating(CGAffineTransform(rotationAngle: piece.turnAt(seconds)))
      return (transform, [.fill(star, piece.pick(colors))])
    }
  }

  static func applause() -> DriftingScene {
    let front = NSColor(hex: 0xFFFF_CB4C)
    let back = NSColor(hex: 0xFFF2_AC3C)
    let edge = NSColor(hex: 0xFFC7_7A1C)
    let fingers: [(CGPoint, CGPoint)] = [
      (CGPoint(x: -0.09, y: -0.02), CGPoint(x: -0.12, y: -0.3)), (CGPoint(x: -0.02, y: -0.04), CGPoint(x: -0.03, y: -0.38)),
      (CGPoint(x: 0.05, y: -0.02), CGPoint(x: 0.06, y: -0.35)), (CGPoint(x: 0.11, y: 0.02), CGPoint(x: 0.14, y: -0.26)),
      (CGPoint(x: -0.08, y: 0.2), CGPoint(x: -0.23, y: 0)),
    ]
    let fingerPath = CGMutablePath()
    for (from, to) in fingers {
      fingerPath.move(to: from)
      fingerPath.addLine(to: to)
    }
    let palm = CGRect(x: -0.14, y: -0.06, width: 0.3, height: 0.38)
    let sparks = CGMutablePath()
    for turn in [-0.5, 0.0, 0.5] as [CGFloat] {
      sparks.move(to: direction(turn - .pi / 2, 0.47))
      sparks.addLine(to: direction(turn - .pi / 2, 0.58))
    }
    let hand = { (color: NSColor, distance: CGFloat, side: CGFloat) -> [PieceMark] in
      let transform = CGAffineTransform(scaleX: -side, y: 1)
        .concatenating(CGAffineTransform(rotationAngle: side * 0.22 * distance))
        .concatenating(CGAffineTransform(translationX: side * (0.045 + distance * 0.16), y: side * -0.035))
      let shape = { (shade: NSColor, extra: CGFloat) -> [PieceMark] in
        let outline = palm.insetBy(dx: -extra / 2, dy: -extra / 2)
        let radius = 0.12 + extra / 2
        return [
          PieceMark(path: fingerPath.transformed(transform), fill: nil, stroke: shade, width: 0.09 + extra),
          .fill(CGPath(roundedRect: outline, cornerWidth: radius, cornerHeight: radius, transform: nil).transformed(transform), shade),
        ]
      }
      return shape(edge, 0.035) + shape(color, 0)
    }
    return DriftingScene(count: 24, speed: (0.06, 0.12), size: (0.1, 0.15), sway: (0.004, 0.015), spin: (7, 9), isRising: true) { piece, seconds in
      let distance = abs(piece.swingAt(seconds))
      var parts = hand(back, distance, 1) + hand(front, distance, -1)
      if distance < 0.35 { parts.append(.stroke(sparks, NSColor(hex: 0xFFFF_F3C4), 0.04)) }
      return (CGAffineTransform(rotationAngle: piece.variant % 2 == 0 ? 0.5 : -0.5), parts)
    }
  }

  static func blueAndWhite() -> DriftingScene {
    let blue = NSColor(hex: 0xFF49_97D0)
    let white = NSColor(hex: 0xFFFF_FFFF)
    let band = { (left: CGFloat, right: CGFloat, phase: CGFloat) -> CGPath in
      let wave = { (x: CGFloat) in sin(x * 2 * .pi + phase) * 0.05 }
      let xs = (0...4).map { left + (right - left) * CGFloat($0) / 4 }
      return polygon(xs.map { CGPoint(x: $0, y: wave($0) - 0.31) } + xs.reversed().map { CGPoint(x: $0, y: wave($0) + 0.31) })
    }
    return DriftingScene(count: 52, speed: (0.07, 0.15), size: (0.05, 0.1), sway: (0.01, 0.03), spin: (1, 2.4)) { piece, seconds in
      let tilt = CGAffineTransform(rotationAngle: piece.swingAt(seconds) * 0.35)
      if piece.variant % 3 == 0 {
        let phase = piece.turnAt(seconds) * 4
        let width: CGFloat = 1 / 3
        let parts = [blue, white, blue].enumerated().map { index, color -> PieceMark in
          let left = CGFloat(index) * width - 0.5
          return .fill(band(left, left + width, phase), color)
        }
        return (tilt, parts)
      }
      let phase = piece.turnAt(seconds) * 3
      let ribbon = polygon((0...12).map { step in CGPoint(x: sin(CGFloat(step) * 0.95 + phase) * 0.14, y: CGFloat(step) / 12 - 0.5) }, closed: false)
      return (tilt, [.stroke(ribbon, piece.variant % 2 == 0 ? blue : white, 0.09)])
    }
  }

  private static func clip(_ subject: [CGPoint], to clipper: [CGPoint]) -> [CGPoint] {
    var output = subject
    for index in 0..<clipper.count {
      let a = clipper[index]
      let b = clipper[(index + 1) % clipper.count]
      let input = output
      output = []
      let inside = { (p: CGPoint) in (b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x) >= 0 }
      for (offset, current) in input.enumerated() {
        let previous = input[(offset + input.count - 1) % input.count]
        let crossing = { () -> CGPoint in
          let d1 = CGPoint(x: current.x - previous.x, y: current.y - previous.y)
          let d2 = CGPoint(x: b.x - a.x, y: b.y - a.y)
          let denominator = d1.x * d2.y - d1.y * d2.x
          let t = ((a.x - previous.x) * d2.y - (a.y - previous.y) * d2.x) / denominator
          return CGPoint(x: previous.x + d1.x * t, y: previous.y + d1.y * t)
        }
        if inside(current) {
          if !inside(previous) { output.append(crossing()) }
          output.append(current)
        } else if inside(previous) {
          output.append(crossing())
        }
      }
    }
    return output
  }
}

struct FireworksScene: AnimationScene {
  private static let launchers = 6
  private static let sparks = 30
  private static let cycle = 3.6
  private static let climb = 0.9
  private static let glow = 1.9
  private static let gravity: CGFloat = 0.05
  private static let colors = [0xFFFF_D75E, 0xFFFF_6B8B, 0xFF6E_C6FF, 0xFF7C_F0B4, 0xFFC9_A2FF, 0xFFFF_FFFF].map { NSColor(hex: UInt32($0)) }

  func marks(_ size: CGSize, _ seconds: Double) -> [Mark] {
    var marks: [Mark] = []
    for launcher in 0..<FireworksScene.launchers {
      let time = seconds - Double(launcher) * FireworksScene.cycle / Double(FireworksScene.launchers)
      if time < 0 { continue }
      var random = SeededRandom(launcher + Int(time / FireworksScene.cycle) * FireworksScene.launchers)
      marks += rocket(size, &random, time.truncatingRemainder(dividingBy: FireworksScene.cycle))
    }
    return marks
  }

  private func rocket(_ size: CGSize, _ random: inout SeededRandom, _ time: Double) -> [Mark] {
    let target = CGPoint(x: CGFloat(0.1 + random.nextDouble() * 0.8) * size.width, y: CGFloat(0.14 + random.nextDouble() * 0.42) * size.height)
    let color = FireworksScene.colors[random.nextInt(FireworksScene.colors.count)]
    let radius = CGFloat(0.17 + random.nextDouble() * 0.12) * size.height
    if time < FireworksScene.climb {
      let progress = CGFloat(time / FireworksScene.climb)
      let eased = 1 - pow(1 - progress, 2)
      let y = size.height + (target.y - size.height) * eased
      return [.line(CGPoint(x: target.x, y: y), CGPoint(x: target.x, y: y + size.height * 0.05 * (1 - progress)), color, width: size.height * 0.005)]
    }
    let age = CGFloat((time - FireworksScene.climb) / FireworksScene.glow)
    guard age < 1 else { return [] }
    let reach = 1 - pow(1 - age, 3)
    let tail = 1 - pow(1 - max(0, age - 0.12), 3)
    let fall = age * age * FireworksScene.gravity * size.height
    let alpha = 1 - age * age
    let trails = CGMutablePath()
    let dots = CGMutablePath()
    let dotRadius = size.height * 0.0055
    for spark in 0..<FireworksScene.sparks {
      let length = radius * (spark % 2 == 0 ? 1 : 0.62)
      let angle = CGFloat(spark) * 2 * .pi / CGFloat(FireworksScene.sparks)
      let head = CGPoint(x: target.x + cos(angle) * length * reach, y: target.y + sin(angle) * length * reach + fall)
      trails.move(to: CGPoint(x: target.x + cos(angle) * length * tail, y: target.y + sin(angle) * length * tail + fall))
      trails.addLine(to: head)
      dots.addEllipse(in: CGRect(x: head.x - dotRadius, y: head.y - dotRadius, width: dotRadius * 2, height: dotRadius * 2))
    }
    return [.stroke(trails, color.withAlphaComponent(alpha * 0.6), width: size.height * 0.004), .fill(dots, color.withAlphaComponent(alpha))]
  }
}

struct SoftLightsScene: AnimationScene {
  private struct Light {
    let center: CGPoint
    let radius: CGFloat
    let pace: Double
    let phase: Double
    let color: NSColor
  }

  private static let entrance = 1.5
  private static let wander: CGFloat = 0.07
  private static let colors = [0xFFFF_D9A0, 0xFFFF_B3D9, 0xFFB9_C7FF, 0xFFFF_F3D6].map { NSColor(hex: UInt32($0)) }
  private let lights: [Light]

  init() {
    var random = SeededRandom(11)
    var scattered: [Light] = []
    for index in 0..<22 {
      let center = CGPoint(x: (Double(index) + random.nextDouble()) / 22, y: random.nextDouble())
      let radius = CGFloat(0.06 + random.nextDouble() * 0.16)
      let pace = 0.2 + random.nextDouble() * 0.35
      let phase = random.nextDouble() * 2 * .pi
      scattered.append(Light(center: center, radius: radius, pace: pace, phase: phase, color: SoftLightsScene.colors[index % 4]))
    }
    lights = scattered
  }

  func marks(_ size: CGSize, _ seconds: Double) -> [Mark] {
    let entrance = CGFloat(min(1, seconds / SoftLightsScene.entrance))
    return lights.map { light in
      let angle = light.phase + seconds * light.pace
      let pulse = CGFloat(0.8 + sin(angle * 2) * 0.2)
      let center = CGPoint(
        x: (light.center.x + CGFloat(sin(angle)) * SoftLightsScene.wander) * size.width,
        y: (light.center.y + CGFloat(cos(angle * 0.8)) * SoftLightsScene.wander) * size.height)
      return .glow(
        center: center, radius: light.radius * size.height * pulse * entrance,
        colors: [light.color.withAlphaComponent(0.5), light.color.withAlphaComponent(0.28), light.color.withAlphaComponent(0)], stops: [0, 0.55, 1])
    }
  }
}
