import AppKit
import Core

public let flamePaths = [innerFlame, outerFlame]

private let innerFlame = "M24.6 26.4 C24 27.1 22.3 28.9 21 30.6 C19.7 32.3 18.2 34.6 17 36.8 C15.8 38.9 14.7 41 14 43.5 C13.3 46 12.7 49.3 12.6 52 C12.5 54.7 13 57.5 13.6 59.8 C14.2 62.1 15.3 64.1 16.5 66 C17.7 67.9 19.3 69.7 21 71 C22.7 72.3 24.6 73.4 26.5 74 C28.4 74.6 30.1 74.9 32.2 74.8 C34.3 74.7 37 74.3 39 73.6 C41 72.9 42.9 71.6 44.5 70.4 C46.1 69.2 47.8 67.2 48.4 66.6 C47.3 66.6 44.1 66.8 42 66.7 C39.9 66.6 37.7 66.4 35.5 66.1 C33.3 65.8 30.9 65.3 29 64.6 C27.1 63.9 25.4 63.1 23.9 62 C22.4 60.9 21 59.5 20 58 C19 56.5 18.4 54.8 18 53 C17.6 51.2 17.6 49.2 17.8 47 C18 44.8 18.4 42.2 19 40 C19.6 37.8 20.4 36.3 21.3 34 C22.2 31.7 24.1 27.7 24.6 26.4 Z"

private let outerFlame = "M50.6 10.8 C49.4 11 45.9 11.2 43.5 12 C41.1 12.8 38.6 14.2 36.5 15.7 C34.4 17.1 32.6 19 31 20.7 C29.4 22.4 28.1 24.1 26.8 26 C25.5 27.9 24.4 29.8 23.4 32 C22.4 34.2 21.6 36.8 21 39 C20.4 41.2 20.1 43.6 20.1 45.5 C20.1 47.4 20.2 48.8 20.8 50.3 C21.4 51.8 22.2 53.1 23.4 54.4 C24.6 55.7 26.3 57.1 28 58 C29.7 58.9 32.7 59.4 33.6 59.7 C32.9 58.9 30.7 56.5 29.6 55 C28.5 53.5 27.7 52.1 27.2 50.6 C26.7 49.1 26.7 47.9 26.8 46.3 C26.9 44.7 27.3 42.8 28 41.2 C28.7 39.6 29.7 38 30.8 36.6 C31.9 35.2 33.8 33.3 34.4 32.6 C35.3 33.4 38 35.7 39.6 37.4 C41.2 39.1 42.8 41.1 44.2 43 C45.6 44.9 46.8 46.9 47.8 49 C48.8 51.1 49.5 53.3 49.9 55.5 C50.3 57.7 50.4 59.9 50.2 62 C50 64.2 49.5 66.6 48.6 68.4 C47.7 70.2 46.3 71.7 44.7 73 C43.1 74.3 41.2 75.2 39 76 C36.8 76.8 34.2 77.2 31.5 77.5 C28.8 77.8 24.1 77.5 22.6 77.5 C23.6 77.9 26.4 79.3 28.5 79.8 C30.6 80.3 32.7 80.7 35 80.6 C37.3 80.5 39.9 80 42.2 79.2 C44.5 78.4 46.9 77.2 49 75.9 C51.1 74.6 53 73 54.6 71.3 C56.2 69.6 57.5 67.5 58.4 65.5 C59.4 63.5 60 61.1 60.3 59 C60.6 56.9 60.5 55.1 60.2 53 C59.9 50.9 59.2 48.6 58.2 46.4 C57.2 44.2 55.9 41.9 54.4 39.8 C52.9 37.7 50.9 35.6 49.4 33.7 C47.9 31.8 46.3 30 45.4 28.2 C44.5 26.4 43.9 24.7 43.8 23 C43.7 21.3 44.4 19.5 45 18 C45.6 16.5 46.7 15.4 47.6 14.2 C48.5 13 50.1 11.4 50.6 10.8 Z"

private let svgCommand = TextPattern("([MLHVCZ])([^MLHVCZ]*)")
private let svgNumber = TextPattern(#"-?[\d.]+"#)

public func pathFromSvg(_ data: String) -> CGPath {
  let path = CGMutablePath()
  var position = CGPoint.zero
  for command in svgCommand.matches(in: data) {
    let letter = command[1] ?? ""
    let values = svgNumber.matches(in: command[2] ?? "").compactMap { Double($0[0] ?? "") }.map { CGFloat($0) }
    let target: CGPoint
    switch letter {
    case "H": target = CGPoint(x: values.last ?? position.x, y: position.y)
    case "V": target = CGPoint(x: position.x, y: values.last ?? position.y)
    case "Z": target = position
    default: target = values.count >= 2 ? CGPoint(x: values[values.count - 2], y: values[values.count - 1]) : position
    }
    switch letter {
    case "M": path.move(to: target)
    case "L", "H", "V": path.addLine(to: target)
    case "C" where values.count >= 6:
      path.addCurve(to: target, control1: CGPoint(x: values[0], y: values[1]), control2: CGPoint(x: values[2], y: values[3]))
    case "Z": path.closeSubpath()
    default: break
    }
    position = target
  }
  return path
}
