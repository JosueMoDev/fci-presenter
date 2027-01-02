import AppKit
import Core

enum SVGPath {
  private static let command = TextPattern("([MLHVCAZ])([^MLHVCAZ]*)")
  private static let number = TextPattern(#"-?[\d.]+"#)

  static func path(_ data: String) -> NSBezierPath {
    let path = NSBezierPath()
    var position = NSPoint.zero
    for match in command.matches(in: data) {
      let letter = match[1] ?? ""
      let values = number.matches(in: match[2] ?? "").compactMap { Double($0[0] ?? "") }.map { CGFloat($0) }
      let target: NSPoint
      switch letter {
      case "H": target = NSPoint(x: values.last ?? position.x, y: position.y)
      case "V": target = NSPoint(x: position.x, y: values.last ?? position.y)
      case "Z": target = position
      default:
        guard values.count >= 2 else { continue }
        target = NSPoint(x: values[values.count - 2], y: values[values.count - 1])
      }
      switch letter {
      case "M": path.move(to: target)
      case "L", "H", "V": path.line(to: target)
      case "C" where values.count >= 6:
        path.curve(
          to: target, controlPoint1: NSPoint(x: values[0], y: values[1]), controlPoint2: NSPoint(x: values[2], y: values[3]))
      case "A" where values.count >= 7:
        addArc(
          path, from: position, to: target, radii: NSSize(width: values[0], height: values[1]), rotation: values[2],
          largeArc: values[3] == 1, clockwise: values[4] == 1)
      case "Z": path.close()
      default: break
      }
      position = target
    }
    return path
  }

  private static func addArc(
    _ path: NSBezierPath, from start: NSPoint, to end: NSPoint, radii: NSSize, rotation: CGFloat, largeArc: Bool,
    clockwise: Bool
  ) {
    var rx = abs(radii.width)
    var ry = abs(radii.height)
    if rx == 0 || ry == 0 || start == end {
      path.line(to: end)
      return
    }
    let phi = rotation * .pi / 180
    let cosPhi = cos(phi)
    let sinPhi = sin(phi)
    let dx = (start.x - end.x) / 2
    let dy = (start.y - end.y) / 2
    let x1 = cosPhi * dx + sinPhi * dy
    let y1 = -sinPhi * dx + cosPhi * dy
    let lambda = (x1 * x1) / (rx * rx) + (y1 * y1) / (ry * ry)
    if lambda > 1 {
      rx *= sqrt(lambda)
      ry *= sqrt(lambda)
    }
    let numerator = rx * rx * ry * ry - rx * rx * y1 * y1 - ry * ry * x1 * x1
    let denominator = rx * rx * y1 * y1 + ry * ry * x1 * x1
    var factor = sqrt(max(0, numerator / denominator))
    if largeArc == clockwise { factor = -factor }
    let cx1 = factor * rx * y1 / ry
    let cy1 = -factor * ry * x1 / rx
    let center = NSPoint(
      x: cosPhi * cx1 - sinPhi * cy1 + (start.x + end.x) / 2, y: sinPhi * cx1 + cosPhi * cy1 + (start.y + end.y) / 2)
    let startAngle = angle(1, 0, (x1 - cx1) / rx, (y1 - cy1) / ry)
    var sweep = angle((x1 - cx1) / rx, (y1 - cy1) / ry, (-x1 - cx1) / rx, (-y1 - cy1) / ry)
    if !clockwise && sweep > 0 { sweep -= 2 * .pi }
    if clockwise && sweep < 0 { sweep += 2 * .pi }
    let segments = max(1, Int(ceil(abs(sweep) / (.pi / 2))))
    let step = sweep / CGFloat(segments)
    let handle = 4 / 3 * tan(step / 4)
    var theta = startAngle
    let point = { (t: CGFloat) -> NSPoint in
      NSPoint(
        x: center.x + rx * cos(t) * cosPhi - ry * sin(t) * sinPhi,
        y: center.y + rx * cos(t) * sinPhi + ry * sin(t) * cosPhi)
    }
    let derivative = { (t: CGFloat) -> NSPoint in
      NSPoint(x: -rx * sin(t) * cosPhi - ry * cos(t) * sinPhi, y: -rx * sin(t) * sinPhi + ry * cos(t) * cosPhi)
    }
    for _ in 0..<segments {
      let next = theta + step
      let from = point(theta)
      let to = point(next)
      let d1 = derivative(theta)
      let d2 = derivative(next)
      path.curve(
        to: to, controlPoint1: NSPoint(x: from.x + handle * d1.x, y: from.y + handle * d1.y),
        controlPoint2: NSPoint(x: to.x - handle * d2.x, y: to.y - handle * d2.y))
      theta = next
    }
  }

  private static func angle(_ ux: CGFloat, _ uy: CGFloat, _ vx: CGFloat, _ vy: CGFloat) -> CGFloat {
    atan2(ux * vy - uy * vx, ux * vx + uy * vy)
  }
}
