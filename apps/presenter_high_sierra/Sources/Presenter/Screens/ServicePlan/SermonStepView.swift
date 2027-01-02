import AppKit
import Core

public func stepHeading(_ step: ServiceStep) -> NSView {
  let title = AppLabel(step.label, font: AppFont.semibold(18))
  title.setAccessibilityRole(.staticText)
  title.setAccessibilitySubrole(nil)
  let help = AppLabel(step.help, font: AppFont.body, color: { $0.mutedText }, lines: 0)
  return stretchedColumn([title, help], spacing: 4)
}

private func mutedLabel(_ text: String) -> AppLabel { AppLabel(text, font: AppFont.regular(13), color: { $0.mutedText }) }

public final class PointListView: LiveView {
  public static let headingHeight: CGFloat = 24
  private static let emptyHeight: CGFloat = 48

  private let context: AppContext
  private var shownKey: String?

  public init(context: AppContext) {
    self.context = context
    super.init(frame: .zero)
    let refresh: () -> Void = { [weak self] in self?.refresh() }
    onChange(context.servicePlan.store, refresh)
    onChange(context.projection.store, refresh)
    refresh()
  }

  public required init?(coder: NSCoder) { nil }

  private func refresh() {
    let sermon = context.servicePlan.state.plan.sermon
    let content = sermon.pointsContent()
    let state = context.projection.state
    let key = sermon.points.map { point in "\(point.id)|\(point.text)|\(isRowLive(state, content, fragmentOf(sermon, point)))" }
      .joined(separator: ";") + "#\(sermon.pointsMode)"
    guard key != shownKey else { return }
    shownKey = key
    removeAllSubviews()
    let context = self.context
    let open: () -> Void = { [weak context] in context?.prompts?.showPoints(at: nil) }
    var headingParts: [NSView] = [mutedLabel("Puntos"), spacer()]
    if !sermon.points.isEmpty {
      let edit = AppButton("Editar", kind: .text, icon: .pencil, onPress: open)
      edit.look = { palette in
        var look = ButtonLook.of(.text, palette)
        look.height = PointListView.headingHeight
        look.padding = Spacing.small
        look.iconSize = 16
        look.foreground = palette.accent
        look.font = AppFont.medium(14)
        return look
      }
      edit.setAccessibilityIdentifier("edit-points")
      headingParts.append(edit)
    }
    let heading = row(headingParts, spacing: 0).fixed(height: PointListView.headingHeight)
    var parts: [NSView] = [heading]
    if sermon.points.isEmpty {
      let write = AppButton("Escribir los puntos", kind: .outlined, icon: .pencil, onPress: open)
      write.look = { palette in
        var look = ButtonLook.of(.outlined, palette)
        look.height = PointListView.emptyHeight
        look.padding = Spacing.medium
        look.foreground = palette.mutedText
        look.border = palette.fieldBorder
        look.alignsLeft = true
        return look
      }
      write.setAccessibilityIdentifier("write-points")
      parts.append(write)
    }
    for (index, point) in sermon.points.enumerated() {
      let fragment = fragmentOf(sermon, point)
      let number = AppLabel("\(index + 1)", font: AppFont.semibold(14), color: { $0.accent })
      number.widthAnchor.constraint(equalToConstant: 20).isActive = true
      let pointRow = ServiceRowView(
        context: context, title: point.text, isLive: isRowLive(state, content, fragment), content: content, fragment: fragment,
        hasLiveButton: true, leading: number, identifier: "point-\(index)",
        onOpen: { [weak context] in context?.prompts?.showPoints(at: point.id) })
      parts.append(MarkFrame(marks: context.marks, id: point.id, child: pointRow))
    }
    _ = pin(stretchedColumn(parts, spacing: Spacing.small))
  }
}

public final class SermonStepView: LiveView, ServiceStepView {
  private static let cardWidth: CGFloat = 300
  private static let textGap: CGFloat = 8
  private static let cardId = "sermon-card"

  private let context: AppContext
  private let marks: MarkGroupView
  private let topic: ServiceTextField
  private let preacher: ServiceTextField
  private let titleMenu: PreacherTitleMenu
  private let sampleHolder = FlippedView()
  private let cardButtons = FlippedView()
  private var shownSermon: Sermon?

  public init(context: AppContext) {
    self.context = context
    marks = MarkGroupView(marks: context.marks)
    let sermon = context.servicePlan.state.plan.sermon
    topic = ServiceTextField(label: "Tema", text: sermon.topic, hint: "Tema de la predicación", identifier: "sermon-topic") {
      [weak context] written in context?.changeSermon { $0.with(topic: written) }
    }
    titleMenu = PreacherTitleMenu(selected: sermon.shownTitle) { [weak context] title in
      context?.changeSermon { $0.with(title: .some(title)) }
    }
    let prefix = FlippedView()
    prefix.translatesAutoresizingMaskIntoConstraints = false
    prefix.addSubview(titleMenu)
    NSLayoutConstraint.activate([
      prefix.widthAnchor.constraint(equalToConstant: PreacherTitleMenu.width + SermonStepView.textGap - 13),
      titleMenu.leadingAnchor.constraint(equalTo: prefix.leadingAnchor, constant: -12),
      titleMenu.centerYAnchor.constraint(equalTo: prefix.centerYAnchor),
      prefix.heightAnchor.constraint(equalTo: titleMenu.heightAnchor),
    ])
    preacher = ServiceTextField(label: "Predica", text: sermon.preacher, hint: "Nombre", prefix: prefix, identifier: "sermon-preacher") {
      [weak context] name in context?.changeSermon { $0.withPreacher(name) }
    }
    super.init(frame: .zero)
    let writing = stretchedColumn([stepHeading(.sermon), topic, preacher], spacing: 20)
    sampleHolder.translatesAutoresizingMaskIntoConstraints = false
    cardButtons.translatesAutoresizingMaskIntoConstraints = false
    let card = stretchedColumn([mutedLabel("Tarjeta en pantalla"), sampleHolder, cardButtons], spacing: Spacing.small)
    let top = SideBySide(
      fixedChild: card, fixedWidth: SermonStepView.cardWidth, child: writing, isFixedFirst: false, spacing: Spacing.large)
    let versesLabel = FlippedView()
    versesLabel.translatesAutoresizingMaskIntoConstraints = false
    let label = mutedLabel("Versículos")
    versesLabel.addSubview(label)
    NSLayoutConstraint.activate([
      versesLabel.heightAnchor.constraint(equalToConstant: PointListView.headingHeight),
      label.leadingAnchor.constraint(equalTo: versesLabel.leadingAnchor), label.centerYAnchor.constraint(equalTo: versesLabel.centerYAnchor),
    ])
    let search = BibleSearchButton(context: context, confirmLabel: verseLabel) { [weak context] chosen in
      _ = context?.servicePlan.add(chosen)
    }
    search.setAccessibilityIdentifier("verse-search")
    let verses = stretchedColumn([versesLabel, search, ServiceItemListView(context: context, section: .verses)], spacing: Spacing.small)
    let bottom = TwoColumns(left: PointListView(context: context), right: verses)
    _ = marks.pin(stretchedColumn([top, bottom], spacing: Spacing.large))
    _ = pin(marks)
    watch(context.servicePlan.store) { [weak self] state in self?.show(state.plan.sermon) }
  }

  public required init?(coder: NSCoder) { nil }

  public var searchTarget: NSView? { topic.focusTarget }

  private func show(_ sermon: Sermon) {
    let context = self.context
    let content = sermon.toProjectable()
    var items: [Markable] = []
    if sermon.hasCard {
      items.append(
        Markable(
          id: SermonStepView.cardId, onProject: { [weak context] in _ = context?.playOrStop(content) },
          onProjectTo: { [weak context] in _ = context?.chooseAndProject(content) }))
    }
    items += markablePoints(context, sermon)
    items += markableItems(context, .verses)
    marks.group.show(items)
    if topic.text != sermon.topic && !isEditing(topic) { topic.text = sermon.topic }
    if preacher.text != sermon.preacher && !isEditing(preacher) { preacher.text = sermon.preacher }
    titleMenu.show(sermon.shownTitle)
    guard sermon != shownSermon else { return }
    let cardChanged = shownSermon.map { cardSampleOf($0) != cardSampleOf(sermon) || $0.hasCard != sermon.hasCard } ?? true
    shownSermon = sermon
    guard cardChanged else { return }
    sampleHolder.removeAllSubviews()
    let sample = ProjectionSample(context: context, content: cardSampleOf(sermon))
    sample.setAccessibilityIdentifier("sermon-sample")
    _ = sampleHolder.pin(MarkFrame(marks: context.marks, id: SermonStepView.cardId, child: sample))
    cardButtons.removeAllSubviews()
    let design = AppButton("Cambiar diseño", kind: .outlined, icon: .grid) { [weak self] in
      guard let self = self else { return }
      askCardDesign(in: self.window, context: self.context)
    }
    design.isTall = true
    design.look = { palette in
      var look = ButtonLook.of(.outlined, palette)
      look.padding = 14
      return look
    }
    design.setAccessibilityIdentifier("change-design")
    let project = ProjectButton(context: context, identifier: "project-sermon", content: sermon.hasCard ? content : nil)
    _ = cardButtons.pin(WrapView(spacing: Spacing.small, items: [project, design]))
  }

  private func isEditing(_ field: ServiceTextField) -> Bool {
    guard let target = field.focusTarget, let window = window else { return false }
    return window.focusedControl === target
  }
}
