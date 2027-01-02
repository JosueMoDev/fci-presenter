import AppKit
import Core

public let readingLabel = "Usar como lectura"

public final class BibleSearchButton: AppButton {
  public init(context: AppContext, confirmLabel: String, shortLabel: String? = nil, onChosen: @escaping (ProjectableContent) -> Void) {
    super.init(shortLabel ?? "Buscar en la Biblia", kind: .outlined, icon: shortLabel == nil ? .search : nil)
    if shortLabel == nil {
      look = { palette in
        var look = ButtonLook.of(.outlined, palette)
        look.height = 48
        look.padding = Spacing.medium
        look.foreground = palette.mutedText
        look.border = palette.fieldBorder
        look.iconSize = 20
        look.alignsLeft = true
        return look
      }
    } else {
      isTall = true
    }
    onPress = { [weak self, weak context] in
      context?.choosePassage(confirmLabel: confirmLabel, onChosen: onChosen).onValue { [weak self] in
        guard let self = self else { return }
        _ = self.window?.makeFirstResponder(self)
      }
    }
  }

  public required init?(coder: NSCoder) { nil }
}

public final class ReadingCard: LiveView {
  private let context: AppContext
  private let reading: ProjectableContent
  private let frameBox = LiveFrame()
  private let live = liveLabel()
  private let preview = AppLabel("", font: AppFont.regular(15), color: { $0.mutedText }, lines: 3)

  public init(context: AppContext, reading: ProjectableContent) {
    self.context = context
    self.reading = reading
    super.init(frame: .zero)
    setAccessibilityIdentifier("reading-card")
    frameBox.onTap = { [weak context] in _ = context?.openItem(reading) }
    let title = AppLabel(reading.title, font: AppFont.semibold(16), lines: 0)
    title.setContentHuggingPriority(.defaultLow, for: .horizontal)
    let change = BibleSearchButton(context: context, confirmLabel: readingLabel, shortLabel: "Cambiar") { [weak context] chosen in
      context?.servicePlan.useAsReading(chosen)
    }
    change.setAccessibilityIdentifier("change-reading")
    let buttons = WrapView(
      spacing: Spacing.small, items: [ProjectButton(context: context, identifier: "project-reading", content: reading), change])
    let body = stretchedColumn([row([title, live], spacing: Spacing.small), preview, buttons], spacing: 12)
    _ = frameBox.pin(body, Insets.all(20))
    _ = pin(MarkFrame(marks: context.marks, id: reading.origin, child: frameBox))
    watch(context.projection.store) { [weak self] state in
      guard let self = self else { return }
      let isLive = isLiveIn(state, reading.origin)
      self.frameBox.isLive = isLive
      self.live.isHidden = !isLive
    }
    if let passage = passageOf(reading.origin) {
      loadPassage(context.bible.source, passage).onValue { [weak self] result in
        switch result {
        case .success(let content): self?.preview.setText(content.fragments.first?.text ?? "")
        case .failure(let reason): self?.preview.setText(bibleFailureText(reason))
        }
      }
    }
  }

  public required init?(coder: NSCoder) { nil }
}

public final class ReadingStepView: LiveView, ServiceStepView {
  private let context: AppContext
  private let marks: MarkGroupView
  private var shown: ProjectableContent??

  public init(context: AppContext) {
    self.context = context
    marks = MarkGroupView(marks: context.marks)
    super.init(frame: .zero)
    _ = pin(marks)
    watch(context.servicePlan.store) { [weak self] state in self?.show(state.plan.reading) }
  }

  public required init?(coder: NSCoder) { nil }

  public var searchTarget: NSView? { nil }

  private func show(_ reading: ProjectableContent?) {
    if let before = shown, before == reading { return }
    shown = .some(reading)
    marks.removeAllSubviews()
    let context = self.context
    guard let reading = reading else {
      marks.group.show([])
      let search = BibleSearchButton(context: context, confirmLabel: readingLabel) { [weak context] chosen in
        context?.servicePlan.useAsReading(chosen)
      }
      search.setAccessibilityIdentifier("reading-search")
      _ = marks.pin(search)
      return
    }
    marks.group.show([
      Markable(
        id: reading.origin, onOpen: { [weak context] in _ = context?.openItem(reading) },
        onProject: { [weak context] in _ = context?.playOrStop(reading) },
        onProjectTo: { [weak context] in _ = context?.chooseAndProject(reading) })
    ])
    _ = marks.pin(ReadingCard(context: context, reading: reading))
  }
}
