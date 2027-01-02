import AppKit
import Core

public let verseLabel = "Agregar"

public func cardSampleOf(_ sermon: Sermon) -> ProjectableContent {
  sermon.with(
    topic: sermon.topic.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Tema" : sermon.topic,
    preacher: sermon.fullPreacher.isEmpty ? "Quién predica" : sermon.fullPreacher, title: .some(nil)
  ).toProjectable()
}

public func fragmentOf(_ sermon: Sermon, _ point: SermonPoint) -> Fragment? {
  let wanted = sermon.fragmentIdOf(point.id)
  return sermon.pointsContent().fragments.first { $0.id == wanted }
}

public func markablePoints(_ context: AppContext, _ sermon: Sermon) -> [Markable] {
  let content = sermon.pointsContent()
  return sermon.points.compactMap { point in
    guard let fragment = fragmentOf(sermon, point) else { return nil }
    return Markable(
      id: point.id, onOpen: { [weak context] in context?.prompts?.showPoints(at: point.id) },
      onProject: { [weak context] in _ = context?.playOrStop(content, fragment: fragment, stopsWhenLive: true) },
      onProjectTo: { [weak context] in _ = context?.chooseAndProject(content, fragment: fragment) })
  }
}

public final class PreacherTitleMenu: NSButton, PaletteObserver, NSMenuDelegate {
  public static let width: CGFloat = 118

  private let label = AppLabel("", font: AppFont.body)
  private let arrow = IconView(.down, size: 16)
  private var selected: PreacherTitle?
  private let onSelect: (PreacherTitle) -> Void
  private var isOpen = false

  public init(selected: PreacherTitle?, onSelect: @escaping (PreacherTitle) -> Void) {
    self.selected = selected
    self.onSelect = onSelect
    super.init(frame: .zero)
    title = ""
    isBordered = false
    focusRingType = .none
    translatesAutoresizingMaskIntoConstraints = false
    target = self
    action = #selector(open)
    setAccessibilityIdentifier("preacher-title")
    setAccessibilityLabel("Trato")
    label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    let content = row([label, spacer(), arrow], spacing: 0)
    addSubview(content)
    NSLayoutConstraint.activate([
      widthAnchor.constraint(equalToConstant: PreacherTitleMenu.width),
      heightAnchor.constraint(equalToConstant: Spacing.tallControlHeight - 2),
      content.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
      content.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
      content.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
    show(selected)
  }

  public required init?(coder: NSCoder) { nil }

  public override var acceptsFirstResponder: Bool { true }

  public override var canBecomeKeyView: Bool { true }

  public func show(_ next: PreacherTitle?) {
    selected = next
    label.setText(next?.label ?? "Trato")
    label.color = { next == nil ? $0.mutedText : $0.text }
    setAccessibilityValue(next?.label ?? "Trato")
  }

  public func paletteDidChange() { needsDisplay = true }

  public override func draw(_ dirtyRect: NSRect) {
    if isOpen {
      palette.border.setFill()
      let path = NSBezierPath(roundedRect: bounds, xRadius: Spacing.controlRadius - 1, yRadius: Spacing.controlRadius - 1)
      path.fill()
    }
    palette.border.setFill()
    NSRect(x: bounds.width - 1, y: 0, width: 1, height: bounds.height).fill()
  }

  public override func keyDown(with event: NSEvent) {
    let opens = [KeyCode.enter, KeyCode.numpadEnter, KeyCode.space, KeyCode.down].contains(event.keyCode)
    if opens && KeyboardState.hasNoModifier(event) {
      if !event.isARepeat { open() }
      return
    }
    super.keyDown(with: event)
  }

  @objc private func open() {
    let menu = NSMenu()
    menu.delegate = self
    menu.autoenablesItems = false
    var marked: NSMenuItem?
    for title in PreacherTitle.allCases {
      let item = NSMenuItem(title: title.label, action: #selector(choose(_:)), keyEquivalent: "")
      item.target = self
      item.representedObject = title.rawValue
      item.state = title == selected ? .on : .off
      item.setAccessibilityIdentifier("preacher-title-\(title.rawValue)")
      menu.addItem(item)
      if title == (selected ?? PreacherTitle.allCases.first) { marked = item }
    }
    menu.minimumWidth = 202
    isOpen = true
    needsDisplay = true
    menu.popUp(positioning: marked, at: NSPoint(x: 0, y: bounds.height + 6), in: self)
  }

  public func menuDidClose(_ menu: NSMenu) {
    isOpen = false
    needsDisplay = true
  }

  @objc private func choose(_ item: NSMenuItem) {
    guard let raw = item.representedObject as? String, let title = PreacherTitle(rawValue: raw) else { return }
    onSelect(title)
  }
}

public func askCardDesign(in window: NSWindow?, context: AppContext) {
  let sermon = context.servicePlan.state.plan.sermon
  var chosen = sermon.design
  var sheet: QuestionSheet?
  var cards: [SampleCard] = []
  let gapSize: CGFloat = 14
  let width: CGFloat = 1160
  let inner = width - Spacing.large * 2
  let columns = min(max(Int((inner + gapSize) / (240 + gapSize)), 1), 3)
  let cardWidth = (inner - gapSize * CGFloat(columns - 1)) / CGFloat(columns)
  cards = CardDesign.allCases.map { design in
    let sample = ProjectionSample(context: context, content: cardSampleOf(sermon.with(design: design)), radius: 0)
    sample.setAccessibilityElement(false)
    let card = SampleCard(label: design.label, isSelected: design == chosen, sample: sample) {
      chosen = design
      for (index, one) in cards.enumerated() { one.isSelected = CardDesign.allCases[index] == design }
    }
    card.setAccessibilityIdentifier("design-\(design)")
    card.widthAnchor.constraint(equalToConstant: cardWidth).isActive = true
    return card
  }
  let grid = WrapView(spacing: gapSize, items: cards)
  let cancel = AppButton("Cancelar", kind: .outlined) { sheet?.close() }
  let use = AppButton("Usar este", kind: .filled) { [weak context] in
    context?.changeSermon { $0.with(design: chosen) }
    context?.showCardDesign(chosen)
    sheet?.close()
  }
  use.setAccessibilityIdentifier("use-design")
  let created = QuestionSheet(
    icon: nil, title: "Diseño de la tarjeta", detail: "Todos usan el fondo que tengas elegido.", content: grid,
    actions: [cancel, use], width: width)
  created.onCancel = { sheet?.close() }
  sheet = created
  created.present(over: window, palette: (window as? PaletteHost)?.palette ?? .dark) {
    sheet = nil
    cards = []
  }
  if let index = CardDesign.allCases.firstIndex(of: sermon.design) { _ = created.makeFirstResponder(cards[index]) }
}
