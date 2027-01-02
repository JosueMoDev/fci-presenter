import AppKit
import Core

private let appearanceLight = NSColor(hex: 0xFFFF_FFFF)
private let appearanceDark = NSColor(hex: 0xFF17_181C)

private func drawn(_ size: NSSize, _ draw: @escaping (NSRect) -> Void) -> NSImage {
  NSImage(size: size, flipped: true) { rect in
    draw(rect)
    return true
  }
}

public func letterSample(_ letters: String, fontSize: CGFloat, theme: ProjectionTheme = ProjectionTheme()) -> (Palette) -> NSImage {
  { palette in
    var attributes: [NSAttributedString.Key: Any] = [
      .font: OutputStyle.font(fontSize, theme), .foregroundColor: palette.text,
    ]
    if theme.hasShadow {
      let shadow = NSShadow()
      shadow.shadowColor = palette.mutedText
      shadow.shadowOffset = NSSize(width: 1.5, height: -1.5)
      shadow.shadowBlurRadius = 0
      attributes[.shadow] = shadow
    }
    let text = NSAttributedString(string: letters, attributes: attributes)
    let size = text.size()
    let box = NSSize(width: ceil(size.width + (theme.hasShadow ? 1.5 : 0)), height: ceil(size.height + (theme.hasShadow ? 1.5 : 0)))
    return drawn(box) { _ in text.draw(at: .zero) }
  }
}

public func toneSample(_ tone: TextTone) -> (Palette) -> NSImage {
  { palette in
    drawn(NSSize(width: 14, height: 14)) { rect in
      let circle = NSBezierPath(ovalIn: rect.insetBy(dx: 0.5, dy: 0.5))
      OutputStyle.colorOf(tone).setFill()
      circle.fill()
      palette.mutedText.setStroke()
      circle.lineWidth = 1
      circle.stroke()
    }
  }
}

public func appearanceSample(_ appearance: Appearance) -> (Palette) -> NSImage {
  { palette in
    drawn(NSSize(width: 14, height: 14)) { rect in
      let shape = NSBezierPath(roundedRect: rect.insetBy(dx: 0.5, dy: 0.5), xRadius: 4, yRadius: 4)
      let left = appearance == .dark ? appearanceDark : appearanceLight
      let right = appearance == .light ? appearanceLight : appearanceDark
      NSGraphicsContext.saveGraphicsState()
      shape.addClip()
      left.setFill()
      NSRect(x: 0, y: 0, width: rect.width / 2, height: rect.height).fill()
      right.setFill()
      NSRect(x: rect.width / 2, y: 0, width: rect.width / 2, height: rect.height).fill()
      NSGraphicsContext.restoreGraphicsState()
      palette.mutedText.setStroke()
      shape.lineWidth = 1
      shape.stroke()
    }
  }
}

public func iconSample(_ icon: AppIcon, size: CGFloat) -> (Palette) -> NSImage {
  { palette in icon.tinted(palette.text, size: size) }
}

public func settingRow(_ label: String, _ children: [NSView]) -> NSView {
  let title = AppLabel(label, font: AppFont.regular(13), color: { $0.mutedText })
  title.lineBreakMode = .byTruncatingTail
  title.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
  let holder = FlippedView()
  holder.translatesAutoresizingMaskIntoConstraints = false
  _ = holder.pin(title)
  holder.heightAnchor.constraint(equalToConstant: 19).isActive = true
  return stretchedColumn([holder, FilledWrapView(spacing: Spacing.small, items: children)], spacing: 6)
}

public enum SettingsColumns {
  public static let gap: CGFloat = 18
  public static let rowGap: CGFloat = 8
  public static let minWindowWidth: CGFloat = 1200

  public static func fitIn(_ window: NSWindow?) -> Bool { (window?.frame.width ?? 0) >= minWindowWidth }

  public static func make(_ left: NSView, _ right: NSView, fits: Bool) -> NSView {
    guard fits else { return stretchedColumn([left, right], spacing: rowGap) }
    let pair = NSStackView(views: [left, right])
    pair.distribution = .fillEqually
    pair.alignment = .top
    pair.spacing = gap
    pair.translatesAutoresizingMaskIntoConstraints = false
    return pair
  }
}
