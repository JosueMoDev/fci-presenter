import AppKit
import Core

public final class WritingToolbar: LiveView {
  private static let side: CGFloat = 36
  private let writing: PointsWriting
  private var buttons: [(TextFormat, AppButton, NSFont)] = []
  private let subpoint: AppButton

  public init(writing: PointsWriting) {
    self.writing = writing
    subpoint = AppButton("Subpunto", kind: .text, icon: .indent)
    super.init(frame: .zero)
    let formats: [(TextFormat, String, String, NSFont)] = [
      (.bold, "Negrita", "B", AppFont.bold(17)),
      (.italic, "Cursiva", "I", NSFontManager.shared.convert(AppFont.regular(17), toHaveTrait: .italicFontMask)),
      (.highlight, "Resaltar", "A", AppFont.semibold(17)),
    ]
    buttons = formats.map { format, tip, letter, font in
      let button = AppButton(letter, kind: .icon) { [weak writing] in writing?.toggle(format) }
      button.toolTip = tip
      button.setAccessibilityLabel(tip)
      button.look = WritingToolbar.look(isOn: false, font: font)
      return (format, button, font)
    }
    subpoint.setAccessibilityIdentifier("toggle-subpoint")
    subpoint.onPress = { [weak writing] in writing?.toggleSubpoint() }
    let up = WritingToolbar.moveButton("Subir", .arrowUp) { [weak writing] in writing?.move(-1) }
    let down = WritingToolbar.moveButton("Bajar", .arrowDown) { [weak writing] in writing?.move(1) }
    let items: [NSView] = buttons.map { $0.1 } as [NSView] + [WritingToolbar.divider(), subpoint, WritingToolbar.divider(), up, down]
    let background = BoxView { BoxLook(fill: $0.raised) }
    _ = background.pin(WrapView(spacing: 6, items: items), Insets.symmetric(horizontal: 10, vertical: 7))
    background.heightAnchor.constraint(greaterThanOrEqualToConstant: 50).isActive = true
    _ = pin(background)
    refresh()
  }

  public required init?(coder: NSCoder) { nil }

  public func refresh() {
    let formats = writing.formats
    for (format, button, font) in buttons {
      let isOn = formats.contains(format)
      button.look = WritingToolbar.look(isOn: isOn, font: font, underline: format == .highlight)
      button.setAccessibilityValue(isOn ? "activado" : "desactivado")
    }
    let isOn = writing.isSubpoint
    subpoint.isEnabled = writing.canBeSubpoint
    subpoint.setAccessibilitySelected(isOn)
    subpoint.look = { palette in
      var look = ButtonLook.of(.text, palette)
      look.height = WritingToolbar.side
      look.padding = 10
      look.foreground = palette.text
      look.background = isOn ? palette.accentSurface : nil
      look.font = AppFont.regular(14)
      return look
    }
  }

  private static func look(isOn: Bool, font: NSFont, underline: Bool = false) -> (Palette) -> ButtonLook {
    { palette in
      var look = ButtonLook.of(.icon, palette)
      look.height = side
      look.minWidth = side
      look.radius = Spacing.small
      look.foreground = palette.text
      look.background = isOn ? palette.accentSurface : nil
      look.font = font
      look.underline = underline ? OutputStyle.warmLine : nil
      return look
    }
  }

  private static func moveButton(_ tip: String, _ icon: AppIcon, _ press: @escaping () -> Void) -> AppButton {
    let button = AppButton("", kind: .icon, icon: icon, onPress: press)
    button.toolTip = tip
    button.setAccessibilityLabel(tip)
    button.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.height = side
      look.minWidth = side
      look.radius = Spacing.small
      look.iconSize = 18
      look.foreground = palette.text
      return look
    }
    return button
  }

  private static func divider() -> NSView { BoxView { BoxLook(fill: $0.border) }.fixed(width: 1, height: 22) }
}

private final class LineMarker: NSView, PaletteObserver {
  private let label = AppLabel("", font: AppFont.semibold(17), color: { $0.accent })
  private var isBullet = false
  private var width: NSLayoutConstraint?

  override init(frame: NSRect) {
    super.init(frame: frame)
    translatesAutoresizingMaskIntoConstraints = false
    setAccessibilityElement(false)
    addSubview(label)
    label.leadingAnchor.constraint(equalTo: leadingAnchor).isActive = true
    label.topAnchor.constraint(equalTo: topAnchor).isActive = true
    width = widthAnchor.constraint(equalToConstant: 34)
    width?.isActive = true
    heightAnchor.constraint(equalToConstant: 22).isActive = true
  }

  required init?(coder: NSCoder) { nil }

  func show(isSubpoint: Bool, number: Int) {
    isBullet = isSubpoint
    label.isHidden = isSubpoint
    label.setText("\(number).")
    width?.constant = isSubpoint ? 56 : 34
    needsDisplay = true
  }

  func paletteDidChange() { needsDisplay = true }

  override func draw(_ dirtyRect: NSRect) {
    guard isBullet else { return }
    let size: CGFloat = 5
    let x = (bounds.width - size) / 2 + (bounds.width - size) / 2 * 0.45
    palette.mutedText.setFill()
    NSBezierPath(ovalIn: NSRect(x: x, y: (bounds.height - size) / 2, width: size, height: size)).fill()
  }
}

private final class WrittenRow: FlippedView {
  let marker = LineMarker()
  let line: WrittenLineView

  init(line: WrittenLineView) {
    self.line = line
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    line.removeFromSuperview()
    _ = pin(row([marker, line], spacing: 0, alignment: .top), Insets.symmetric(horizontal: 0, vertical: 6))
  }

  required init?(coder: NSCoder) { nil }
}

private final class TapToFocusView: FlippedView {
  var onTap: (() -> Void)?

  override func mouseDown(with event: NSEvent) { onTap?() }
}

public final class PointsEditorView: LiveView {
  private static let height: CGFloat = 396
  private let writing: PointsWriting
  public let toolbar: WritingToolbar
  private let stack = NSStackView()
  private var rows: [String: WrittenRow] = [:]

  public init(writing: PointsWriting) {
    self.writing = writing
    toolbar = WritingToolbar(writing: writing)
    super.init(frame: .zero)
    stack.orientation = .vertical
    stack.alignment = .leading
    stack.spacing = 0
    stack.translatesAutoresizingMaskIntoConstraints = false
    let tapArea = TapToFocusView()
    tapArea.translatesAutoresizingMaskIntoConstraints = false
    tapArea.onTap = { [weak writing] in writing?.focusActive() }
    _ = tapArea.pin(stack, Insets.symmetric(horizontal: 20, vertical: Spacing.medium - 2))
    let scroll = hiddenScroll(tapArea)
    let divider = BoxView { BoxLook(fill: $0.border) }.fixed(height: 1)
    let box = BoxView { palette in
      var look = BoxLook(fill: palette.background, border: palette.fieldBorder, radius: 12)
      look.borderWidth = 1
      return look
    }
    box.wantsLayer = true
    box.layer?.cornerRadius = 12
    box.layer?.masksToBounds = true
    _ = box.pin(stretchedColumn([toolbar, divider, scroll]))
    box.heightAnchor.constraint(equalToConstant: PointsEditorView.height).isActive = true
    _ = pin(box)
    refresh()
  }

  public required init?(coder: NSCoder) { nil }

  public func refresh() {
    toolbar.refresh()
    let lines = writing.lines
    let ids = Set(lines.map { $0.id })
    for id in rows.keys where !ids.contains(id) { rows[id] = nil }
    let ordered: [WrittenRow] = lines.enumerated().map { index, line in
      let view = writing.lineOf(line)
      let shown: WrittenRow
      if let existing = rows[line.id], existing.line === view {
        shown = existing
      } else {
        shown = WrittenRow(line: view)
        rows[line.id] = shown
      }
      let number = writing.numberOf(index)
      shown.marker.show(isSubpoint: line.isSubpoint, number: number)
      view.place(isSubpoint: line.isSubpoint, number: number, hint: lines.count == 1 ? "Escribe o pega los puntos" : nil)
      view.setAccessibilityIdentifier("written-line-\(index)")
      return shown
    }
    if stack.arrangedSubviews != ordered {
      for view in stack.arrangedSubviews where !ordered.contains(where: { $0 === view }) { stack.removeView(view) }
      for (index, view) in ordered.enumerated() {
        if index < stack.arrangedSubviews.count, stack.arrangedSubviews[index] === view { continue }
        stack.insertArrangedSubview(view, at: index)
        view.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
      }
    }
  }
}

public final class PointsPreviewView: LiveView {
  private static let modes: [(PointsMode, String)] = [(.oneByOne, "Uno por uno"), (.adding, "Se van sumando"), (.together, "Todos juntos")]
  private let context: AppContext
  private let writing: PointsWriting
  private let sampleHolder = FlippedView()
  private let browser = FlippedView()
  private let modesHolder = FlippedView()
  private var shownKey: String?

  public init(context: AppContext, writing: PointsWriting) {
    self.context = context
    self.writing = writing
    super.init(frame: .zero)
    for holder in [sampleHolder, browser, modesHolder] { holder.translatesAutoresizingMaskIntoConstraints = false }
    let label = { (text: String) in AppLabel(text, font: AppFont.regular(13), color: { $0.mutedText }) }
    _ = pin(
      stretchedColumn(
        [label("Así se ve en la pantalla"), sampleHolder, browser, gap(Spacing.small), label("Cómo se proyectan"), modesHolder],
        spacing: Spacing.small))
    refresh()
  }

  public required init?(coder: NSCoder) { nil }

  public func refresh() {
    let sermon = writing.sermon
    let content = sermon.pointsContent()
    let fragments = content.fragments
    let shown = writing.shownPoint
    let fragment = fragments.isEmpty
      ? Fragment(id: "", text: "", layout: .point, points: PointsSlide(mode: sermon.pointsMode, points: [], topic: sermon.topic.trimmed()))
      : fragments[min(max(shown, 0), fragments.count - 1)]
    let key = "\(fragment.hashValue)|\(sermon.pointsMode)|\(shown)|\(fragments.count)"
    guard key != shownKey else { return }
    shownKey = key
    sampleHolder.removeAllSubviews()
    let sample = ProjectionSample(context: context, content: content, fragment: fragment)
    sample.setAccessibilityIdentifier("points-sample")
    _ = sampleHolder.pin(sample)
    let isTogether = sermon.pointsMode == .together
    browser.removeAllSubviews()
    browser.isHidden = isTogether
    if !isTogether { _ = browser.pin(browserRow(sermon.points.count, shown)) }
    modesHolder.removeAllSubviews()
    let buttons: [NSView] = PointsPreviewView.modes.map { mode, label in
      let button = ChoiceButton(label, isSelected: mode == sermon.pointsMode, height: Spacing.tallControlHeight) { [weak writing] in
        writing?.project(mode)
      }
      button.setAccessibilityIdentifier("points-mode-\(mode)")
      return button
    }
    _ = modesHolder.pin(WrapView(spacing: Spacing.small, items: buttons))
  }

  private func browserRow(_ count: Int, _ shown: Int) -> NSView {
    let previous = AppButton("", kind: .icon, icon: .left) { [weak writing] in writing?.browse(-1) }
    previous.toolTip = "Punto anterior"
    previous.setAccessibilityLabel("Punto anterior")
    previous.isEnabled = shown > 0
    let next = AppButton("", kind: .icon, icon: .right) { [weak writing] in writing?.browse(1) }
    next.toolTip = "Punto siguiente"
    next.setAccessibilityLabel("Punto siguiente")
    next.isEnabled = shown < count - 1
    let label = AppLabel(count == 0 ? "" : "Punto \(shown + 1) de \(count)", font: AppFont.body)
    return row([spacer(), previous, label, next, spacer()], spacing: Spacing.small)
  }
}

public final class CitationNoticesView: LiveView {
  private static let maxNotices = 2
  private let context: AppContext
  private let passages: CitedPassages
  private var shownKey: String?
  public private(set) var accepted: [WrittenCitation] = []
  public var points: [SermonPoint] = []

  public init(context: AppContext, passages: CitedPassages) {
    self.context = context
    self.passages = passages
    super.init(frame: .zero)
    onChange(context.servicePlan.store) { [weak self] in self?.refresh() }
  }

  public required init?(coder: NSCoder) { nil }

  public func refresh() {
    let plan = context.servicePlan.state.plan
    let offered = citationsInPoints(points, passages.books)
      .filter { !isAlreadyIn(plan, $0) && passages.passage($0) != nil }
    let shown = Array((offered.filter { !accepted.contains($0) } + offered.filter { accepted.contains($0) }).prefix(CitationNoticesView.maxNotices))
    let key = shown.map { "\(labelOf($0))|\(accepted.contains($0))" }.joined(separator: ";")
    guard key != shownKey else { return }
    shownKey = key
    removeAllSubviews()
    _ = pin(stretchedColumn(shown.map(notice), spacing: Spacing.small))
  }

  private func notice(_ citation: WrittenCitation) -> NSView {
    let isAccepted = accepted.contains(citation)
    let box = BoxView { BoxLook(fill: $0.accentSurface, radius: Spacing.controlRadius) }
    box.heightAnchor.constraint(greaterThanOrEqualToConstant: Spacing.tallControlHeight).isActive = true
    let text = NSMutableAttributedString(string: labelOf(citation), attributes: [.font: AppFont.semibold(14)])
    text.append(NSAttributedString(string: isAccepted ? " se agregará al guardar" : " está en tus puntos", attributes: [.font: AppFont.body]))
    let label = AppLabel("", font: AppFont.body, lines: 0)
    label.attributedStringValue = text
    label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    NSAccessibility.post(element: label, notification: .announcementRequested, userInfo: [.announcement: text.string])
    var parts: [NSView] = [IconView(isAccepted ? .check : .book, size: 18, color: { $0.accent }), label, spacer()]
    if !isAccepted {
      parts.append(AppButton("Agregar a versículos", kind: .text) { [weak self] in
        guard let self = self else { return }
        if !self.accepted.contains(citation) { self.accepted.append(citation) }
        self.refresh()
      })
    }
    _ = box.pin(row(parts, spacing: 10), Insets(top: 0, left: 14, bottom: 0, right: 6))
    return box
  }
}
