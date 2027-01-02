import AppKit

public enum AppIcon: CaseIterable {
  case music, book, megaphone, checklist, screen, television, tablet, sliders, search, add, check, doneAll, close
  case left, right, up, down, arrowUp, arrowDown, indent, grid, eraser, image, document, transparent, translucent
  case opaque, live, trash, drag, alignCenter, alignJustify, folder, textSize, importFile, folderMove, cable
  case airPlay, sidecar, play, bell, bellOff, hourglass, stopwatch, pause, toStart, rewind, fastForward, volume
  case volumeOff, film, screenPlay, screenPlayOff, power, pencil, openOutside, history, party, coins

  public func image(size: CGFloat = 24) -> NSImage {
    if let name = systemName, let system = NSImage(named: name) {
      let scale = size / max(system.size.width, system.size.height, 1) * 0.8
      let drawn = NSSize(width: system.size.width * scale, height: system.size.height * scale)
      let square = NSImage(size: NSSize(width: size, height: size), flipped: false) { bounds in
        let origin = NSPoint(x: (bounds.width - drawn.width) / 2, y: (bounds.height - drawn.height) / 2)
        system.draw(in: NSRect(origin: origin, size: drawn))
        return true
      }
      square.isTemplate = true
      return square
    }
    let drawing = SVGPath.path(lineData)
    let image = NSImage(size: NSSize(width: size, height: size), flipped: true) { bounds in
      let transform = AffineTransform(scale: bounds.width / 24)
      guard let path = drawing.copy() as? NSBezierPath else { return false }
      path.transform(using: transform)
      path.lineWidth = 1.5 * bounds.width / 24
      path.lineCapStyle = .round
      path.lineJoinStyle = .round
      NSColor.black.setStroke()
      path.stroke()
      return true
    }
    image.isTemplate = true
    return image
  }

  public func tinted(_ color: NSColor, size: CGFloat = 24) -> NSImage {
    let template = image(size: size)
    return NSImage(size: template.size, flipped: false) { bounds in
      template.draw(in: bounds)
      color.set()
      bounds.fill(using: .sourceAtop)
      return true
    }
  }

  private var systemName: NSImage.Name? {
    switch self {
    case .search: return NSImage.touchBarSearchTemplateName
    case .add: return NSImage.addTemplateName
    case .close: return NSImage.stopProgressTemplateName
    case .left: return NSImage.goLeftTemplateName
    case .right: return NSImage.goRightTemplateName
    case .up: return NSImage.touchBarGoUpTemplateName
    case .down: return NSImage.touchBarGoDownTemplateName
    case .trash: return NSImage.touchBarDeleteTemplateName
    case .pencil: return NSImage.touchBarComposeTemplateName
    case .folder: return NSImage.touchBarFolderTemplateName
    case .folderMove: return NSImage.touchBarFolderMoveToTemplateName
    case .importFile: return NSImage.touchBarDownloadTemplateName
    case .openOutside: return NSImage.touchBarOpenInBrowserTemplateName
    case .history: return NSImage.touchBarHistoryTemplateName
    case .play: return NSImage.touchBarPlayTemplateName
    case .pause: return NSImage.touchBarPauseTemplateName
    case .rewind: return NSImage.touchBarRewindTemplateName
    case .fastForward: return NSImage.touchBarFastForwardTemplateName
    case .toStart: return NSImage.touchBarSkipToStartTemplateName
    case .volume: return NSImage.touchBarAudioOutputVolumeHighTemplateName
    case .volumeOff: return NSImage.touchBarAudioOutputMuteTemplateName
    case .alignCenter: return NSImage.touchBarTextCenterAlignTemplateName
    case .alignJustify: return NSImage.touchBarTextJustifiedAlignTemplateName
    case .checklist: return NSImage.touchBarTextListTemplateName
    default: return nil
    }
  }

  private var lineData: String {
    switch self {
    case .music: return "M9 18V6L19 4V16M4 18A2.5 2.5 0 0 1 9 18A2.5 2.5 0 0 1 4 18Z M14 16A2.5 2.5 0 0 1 19 16A2.5 2.5 0 0 1 14 16Z"
    case .book: return "M12 6.5C10 5 7 4.5 3.5 5V18.5C7 18 10 18.5 12 20 C14 18.5 17 18 20.5 18.5V5C17 4.5 14 5 12 6.5V20"
    case .megaphone: return "M4 10V14H7L16 18.5V5.5L7 10ZM7.5 14.3L9 19.5H11.5L10.6 15.8 M19 9.5C20.3 11 20.3 13 19 14.5"
    case .checklist: return "M4 7L5.5 8.5L8.5 5.5M12 7H20M4 16.5L5.5 18L8.5 15M12 16.5H20"
    case .screen: return "M3.5 5H20.5V16H3.5ZM12 16V20M8 20H16"
    case .television: return "M3.5 5H20.5V16.5H3.5ZM8.5 20H15.5"
    case .tablet: return "M6 3.5H18V20.5H6ZM11 17.5H13"
    case .sliders: return "M4 7H13M17 7H20M4 17H7M11 17H20M13 7A2 2 0 0 1 17 7 A2 2 0 0 1 13 7ZM7 17A2 2 0 0 1 11 17A2 2 0 0 1 7 17Z"
    case .search: return "M4.5 11A6.5 6.5 0 0 1 17.5 11A6.5 6.5 0 0 1 4.5 11ZM15.8 15.8 L20.5 20.5"
    case .add: return "M12 5V19M5 12H19"
    case .check: return "M5 12.5L10 17.5L19 7"
    case .doneAll: return "M2.5 12.5L7 17L16 7.5M12 16L13 17L21.5 8"
    case .close: return "M6 6L18 18M18 6L6 18"
    case .left: return "M15 5L8 12L15 19"
    case .right: return "M9 5L16 12L9 19"
    case .up: return "M5 15L12 8L19 15"
    case .down: return "M5 9L12 16L19 9"
    case .arrowUp: return "M12 20V4M5.5 10.5L12 4L18.5 10.5"
    case .arrowDown: return "M12 4V20M5.5 13.5L12 20L18.5 13.5"
    case .indent: return "M3 8L7 12L3 16M10.5 7H21M12.5 12H21M10.5 17H21"
    case .grid: return "M4 5H11V11H4ZM13 5H20V11H13ZM4 13H11V19H4ZM13 13H20V19H13Z"
    case .eraser: return "M8.5 19.5L3.5 14.5L13.5 4.5L20.5 11.5L12.5 19.5ZM8 10L15 17M8.5 19.5H20.5"
    case .image: return "M4 5H20V19H4ZM4 16L9 11L13 15L15.5 12.5L20 17M14.2 8.8 A1.3 1.3 0 0 1 16.8 8.8A1.3 1.3 0 0 1 14.2 8.8Z"
    case .document: return "M6 3.5H14L18 7.5V20.5H6ZM14 3.5V7.5H18M9 12.5H15M9 16H13"
    case .transparent: return "M3.5 12A8.5 8.5 0 0 1 20.5 12A8.5 8.5 0 0 1 3.5 12Z"
    case .translucent:
      return "M3.5 12A8.5 8.5 0 0 1 20.5 12A8.5 8.5 0 0 1 3.5 12Z M12 3.5V20.5M12 6H18M12 9H20M12 12H20.5M12 15H20M12 18H18"
    case .opaque: return "M3.5 12A8.5 8.5 0 0 1 20.5 12A8.5 8.5 0 0 1 3.5 12Z M6 6H18M4 9H20M3.5 12H20.5M4 15H20M6 18H18"
    case .live:
      return "M10.4 12A1.6 1.6 0 0 1 13.6 12A1.6 1.6 0 0 1 10.4 12ZM8.8 15.2 A4.5 4.5 0 0 1 8.8 8.8M15.2 8.8A4.5 4.5 0 0 1 15.2 15.2M5.8 18.2 A8.8 8.8 0 0 1 5.8 5.8M18.2 5.8A8.8 8.8 0 0 1 18.2 18.2"
    case .trash: return "M5 7H19M9 7V4.5H15V7M7 7L7.8 20H16.2L17 7M10.3 11V16M13.7 11V16"
    case .drag:
      return "M8.4 6A0.6 0.6 0 0 1 9.6 6A0.6 0.6 0 0 1 8.4 6ZM8.4 12 A0.6 0.6 0 0 1 9.6 12A0.6 0.6 0 0 1 8.4 12ZM8.4 18 A0.6 0.6 0 0 1 9.6 18A0.6 0.6 0 0 1 8.4 18ZM14.4 6 A0.6 0.6 0 0 1 15.6 6A0.6 0.6 0 0 1 14.4 6ZM14.4 12 A0.6 0.6 0 0 1 15.6 12A0.6 0.6 0 0 1 14.4 12ZM14.4 18 A0.6 0.6 0 0 1 15.6 18A0.6 0.6 0 0 1 14.4 18Z"
    case .alignCenter: return "M4 6.5H20M7 12H17M4 17.5H20"
    case .alignJustify: return "M4 6.5H20M4 12H20M4 17.5H20"
    case .folder: return "M3.5 18.5V5.5H9L11 8H18.5V10.5M3.5 18.5L6.5 10.5H21.5L18.5 18.5Z"
    case .textSize: return "M3.5 7V5H14V7M8.75 5V19M6.5 19H11M14 12.5V11H21V12.5M17.5 11V19M16 19H19"
    case .importFile: return "M12 3.5V14.5M7.5 10L12 14.5L16.5 10M4 15.5V20H20V15.5"
    case .folderMove: return "M3.5 18.5V5.5H9L11 8H20.5V18.5ZM8.5 13.2H15.5M13 10.7L15.5 13.2L13 15.7"
    case .cable: return "M8.5 7.5H12A4.5 4.5 0 0 1 12 16.5H8.5ZM3.5 10H8.5M3.5 14H8.5M16.5 12H20.5"
    case .airPlay: return "M8 16H4V5H20V16H16M12 13.5L17 19.5H7Z"
    case .sidecar: return "M12 16.5H3.5V5H18V8M14.5 10.5H20.5V20H14.5ZM9 20H11.5"
    case .play: return "M7 5L18.5 12L7 19Z"
    case .bell: return "M5.5 17H18.5L17 14.5V10.5A5 5 0 0 0 7 10.5V14.5ZM12 5.5V4 M10 19.5A2.2 2.2 0 0 0 14 19.5"
    case .bellOff: return "M5.5 17H18.5L17 14.5V10.5A5 5 0 0 0 7 10.5V14.5ZM12 5.5V4 M10 19.5A2.2 2.2 0 0 0 14 19.5M4 4L20 20"
    case .hourglass: return "M7 4H17M7 20H17M8.5 4V7.5L12 12L15.5 7.5V4M8.5 20V16.5L12 12L15.5 16.5V20"
    case .stopwatch: return "M5 13.5A7 7 0 0 1 19 13.5A7 7 0 0 1 5 13.5ZM12 13.5V9.5M10 3.5H14 M12 3.5V6.5"
    case .pause: return "M8.5 5V19M15.5 5V19"
    case .toStart: return "M6 5V19M18.5 5L9 12L18.5 19Z"
    case .rewind: return "M11.5 6L3.5 12L11.5 18ZM20 6L12 12L20 18Z"
    case .fastForward: return "M12.5 6L20.5 12L12.5 18ZM4 6L12 12L4 18Z"
    case .volume: return "M4 9.5V14.5H7.5L12.5 19V5L7.5 9.5ZM15.5 9A4.2 4.2 0 0 1 15.5 15 M18 6.5A7.8 7.8 0 0 1 18 17.5"
    case .volumeOff: return "M4 9.5V14.5H7.5L12.5 19V5L7.5 9.5ZM16 9.5L21 14.5M21 9.5L16 14.5"
    case .film: return "M3.5 5H20.5V19H3.5ZM7.5 5V19M16.5 5V19M3.5 9.7H7.5M3.5 14.3H7.5 M16.5 9.7H20.5M16.5 14.3H20.5"
    case .screenPlay: return "M3.5 5H20.5V16H3.5ZM12 16V20M8 20H16M10.3 8L14.3 10.5L10.3 13Z"
    case .screenPlayOff: return "M3.5 5H20.5V16H3.5ZM12 16V20M8 20H16M10.3 8L14.3 10.5L10.3 13Z M4 2.5L20 21.5"
    case .power: return "M12 3.5V11.5M7.6 6.4A7.5 7.5 0 1 0 16.4 6.4"
    case .pencil: return "M4.5 19.5L5.5 15L16 4.5L19.5 8L9 18.5ZM13.5 7L17 10.5"
    case .openOutside: return "M10 5H5V19H19V14M13.5 4.5H19.5V10.5M19.5 4.5L11 13"
    case .history: return "M4 8.5L6.3 6.3A8 8 0 1 1 4 12M4 4.5V8.5H8M12 8V12.5L15 14.5"
    case .party:
      return "M4 20L8.5 8.5L15.5 15.5ZM7 12.5L11.5 17M13 7C13 5.5 14 4 15.5 4 M17 11C18.5 11 20 10 20 8.5M14.5 9.5L18.5 5.5M20 14V14.5M10 4V4.5 M20.5 3.5V4"
    case .coins:
      return "M3 9A6 6 0 0 1 15 9A6 6 0 0 1 3 9ZM17.5 10.2A6 6 0 1 1 10.2 17.5 M10.8 7.3C10.3 6.5 7.3 6.2 7.3 7.8C7.3 9.4 10.9 8.6 10.9 10.3 C10.9 11.9 7.6 11.7 7.1 10.7M9 5.5V6.4M9 11.6V12.5"
    }
  }
}
