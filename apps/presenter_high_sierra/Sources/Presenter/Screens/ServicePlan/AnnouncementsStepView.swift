import AppKit
import Core

public final class AnnouncementForm: LiveView {
  private let context: AppContext
  private let field = AppTextField(placeholder: "Escribe el anuncio")
  private let box: FieldBox
  private let problem = AppLabel("", font: AppFont.regular(12), color: { $0.danger }, lines: 0)

  public init(context: AppContext) {
    self.context = context
    box = FieldBox(field, isTall: true)
    super.init(frame: .zero)
    box.look = { BoxLook(fill: $0.raised, border: $0.fieldBorder, radius: Spacing.controlRadius) }
    field.setAccessibilityIdentifier("announcement-text")
    field.onChange = { [weak self] _ in self?.show(nil) }
    field.onSubmit = { [weak self] _ in self?.add() }
    let button = AppButton("Agregar", kind: .outlined) { [weak self] in self?.add() }
    button.isTall = true
    button.setAccessibilityIdentifier("add-announcement")
    problem.isHidden = true
    _ = pin(row([stretchedColumn([box, problem], spacing: 4), button], spacing: Spacing.small, alignment: .top))
  }

  public required init?(coder: NSCoder) { nil }

  public var focusTarget: NSView { field }

  private func show(_ text: String?) {
    problem.setText(text ?? "")
    problem.isHidden = text == nil
    box.hasError = text != nil
  }

  private func add() {
    let written = field.text
    context.addAnnouncement(written).onValue { [weak self] result in
      guard let self = self else { return }
      switch result {
      case .added:
        if self.field.text == written { self.field.text = "" }
        self.show(nil)
      case .empty: self.show("Escribe el anuncio.")
      case .repeated: self.show("Ese anuncio ya está en la lista.")
      case .failed: self.show("No se pudo guardar. Intenta de nuevo.")
      }
    }
  }
}

public final class VisitorNamesView: LiveView {
  private let names: [String]
  private let onChangeName: (Int, String) -> Void
  private let onRemove: (Int) -> Void
  private var edited: String?
  private var written = ""

  public init(names: [String], onChange: @escaping (Int, String) -> Void, onRemove: @escaping (Int) -> Void) {
    self.names = names
    onChangeName = onChange
    self.onRemove = onRemove
    super.init(frame: .zero)
    build()
  }

  public required init?(coder: NSCoder) { nil }

  private func build() {
    removeAllSubviews()
    var parts: [NSView] = []
    if let edited = edited, names.contains(edited) {
      let field = ServiceTextField(label: "Corregir el texto", text: edited, identifier: "visitor-edit") { [weak self] text in
        self?.written = text
      }
      field.onSubmit = { [weak self] in self?.finish() }
      let done = AppButton("Listo", kind: .outlined) { [weak self] in self?.finish() }
      done.isTall = true
      done.setAccessibilityIdentifier("visitor-edit-done")
      parts.append(row([field, done], spacing: Spacing.small, alignment: .bottom))
      DispatchQueue.main.async { field.focus() }
    }
    parts.append(WrapView(spacing: Spacing.small, items: names.enumerated().map { chip($0.offset, $0.element) }))
    _ = pin(stretchedColumn(parts, spacing: Spacing.medium))
  }

  private func chip(_ index: Int, _ name: String) -> NSView {
    let box = BoxView { BoxLook(fill: $0.raised, border: $0.border, radius: Spacing.controlRadius) }
    box.setAccessibilityIdentifier("visitor-\(index)")
    let edit = AppButton(name, kind: .text) { [weak self] in
      self?.edited = name
      self?.written = name
      self?.build()
    }
    edit.look = { palette in
      var look = ButtonLook.of(.text, palette)
      look.foreground = palette.text
      look.padding = 12
      return look
    }
    edit.toolTip = "Corregir"
    let remove = AppButton("", kind: .icon, icon: .close) { [weak self] in self?.onRemove(index) }
    remove.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.iconSize = 16
      return look
    }
    remove.toolTip = "Quitar a \(name)"
    remove.setAccessibilityLabel("Quitar a \(name)")
    _ = box.pin(row([edit, remove], spacing: 0))
    return box
  }

  private func finish() {
    if let index = names.firstIndex(where: { $0 == edited }) { onChangeName(index, written) }
    edited = nil
    build()
  }
}

public final class VisitorsDetails: LiveView {
  private let context: AppContext
  private let message: ServiceTextField
  private let paceHolder = FlippedView()
  private let namesHolder = FlippedView()
  private var shown: Visitors?

  public init(context: AppContext) {
    self.context = context
    let visitors = context.servicePlan.state.plan.visitors
    var change: ((String) -> Void)?
    message = ServiceTextField(label: "Mensaje", text: visitors.message, identifier: "visitors-message") { change?($0) }
    super.init(frame: .zero)
    change = { [weak self] text in
      guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
      _ = self?.change { $0.with(message: text) }
    }
    paceHolder.translatesAutoresizingMaskIntoConstraints = false
    namesHolder.translatesAutoresizingMaskIntoConstraints = false
    let entry = EntryForm(fieldIdentifier: "visitor-text", buttonIdentifier: "add-visitor", hint: "Escribe un texto, o pega varios") {
      [weak self] written in
      (self?.change { $0.withNamesFrom(written) } ?? false) ? nil : "Ese texto ya está en la lista."
    }
    _ = pin(stretchedColumn([message, paceHolder, entry, namesHolder], spacing: Spacing.medium), Insets.all(Spacing.medium))
    watch(context.servicePlan.store) { [weak self] state in self?.show(state.plan.visitors) }
  }

  public required init?(coder: NSCoder) { nil }

  private func show(_ visitors: Visitors) {
    let before = shown
    shown = visitors
    if before?.message != visitors.message, window?.focusedControl !== message.focusTarget { message.text = visitors.message }
    if before?.passesAlone != visitors.passesAlone {
      paceHolder.removeAllSubviews()
      let context = self.context
      let choices: [(Bool, String)] = [(true, "Automático"), (false, "Manual")]
      _ = paceHolder.pin(
        WrapView(
          spacing: Spacing.small,
          items: [AppLabel("Pasar los textos", font: AppFont.body)]
            + choices.map { isAutomatic, label in
              let button = ChoiceButton(label, isSelected: visitors.passesAlone == isAutomatic) { [weak context] in
                context?.changeVisitorsPace(passesAlone: isAutomatic)
              }
              button.setAccessibilityIdentifier("visitors-pace-\(isAutomatic ? "auto" : "manual")")
              return button
            }))
    }
    guard before?.names != visitors.names else { return }
    namesHolder.removeAllSubviews()
    namesHolder.isHidden = visitors.names.isEmpty
    guard !visitors.names.isEmpty else { return }
    _ = namesHolder.pin(
      VisitorNamesView(
        names: visitors.names, onChange: { [weak self] index, name in _ = self?.change { $0.withName(index, name) } },
        onRemove: { [weak self] index in _ = self?.change { $0.withoutName(index) } }))
  }

  private func change(_ edit: (Visitors) -> Visitors) -> Bool {
    let before = context.servicePlan.state.plan.visitors
    let after = edit(before)
    guard after != before else { return false }
    context.servicePlan.writeVisitors(after)
    return true
  }
}

public final class VisitorsCard: LiveView {
  private let context: AppContext
  private let isOpen: Store<Bool>
  private let header = FlippedView()
  private let detailsHolder = FlippedView()
  private var shownKey: String?

  public init(context: AppContext, isOpen: Store<Bool>) {
    self.context = context
    self.isOpen = isOpen
    super.init(frame: .zero)
    header.translatesAutoresizingMaskIntoConstraints = false
    detailsHolder.translatesAutoresizingMaskIntoConstraints = false
    _ = pin(stretchedColumn([header, detailsHolder]))
    let refresh: () -> Void = { [weak self] in self?.refresh() }
    onChange(context.servicePlan.store, refresh)
    onChange(context.projection.store, refresh)
    watch(isOpen) { [weak self] open in self?.showDetails(open) }
    refresh()
  }

  public required init?(coder: NSCoder) { nil }

  private func showDetails(_ open: Bool) {
    detailsHolder.isHidden = !open
    guard open != !detailsHolder.subviews.isEmpty else { return }
    detailsHolder.removeAllSubviews()
    if open { _ = detailsHolder.pin(VisitorsDetails(context: context)) }
  }

  private func refresh() {
    let visitors = context.servicePlan.state.plan.visitors
    let isLive = isLiveIn(context.projection.state, Visitors.origin)
    let key = "\(visitors)|\(isLive)"
    guard key != shownKey else { return }
    shownKey = key
    let toggle: () -> Void = { [weak self] in
      guard let self = self else { return }
      self.isOpen.set(!self.isOpen.value)
    }
    let hasNames = !visitors.names.isEmpty
    header.removeAllSubviews()
    _ = header.pin(
      ServiceRowView(
        context: context, title: "Bienvenidas y listas", isLive: isLive, content: visitors.toProjectable(), canProject: hasNames,
        leading: IconView(.party, size: 20), subtitle: hasNames ? nil : "Escribe un texto para proyectar",
        note: hasNames ? countOf(visitors) : nil, identifier: "plan-visitors", onEdit: toggle, onOpen: toggle))
  }

  private func countOf(_ visitors: Visitors) -> String {
    let count = visitors.names.count
    let names = count == 1 ? "1 texto" : "\(count) textos"
    return visitors.pageCount > 1 ? "\(names), \(visitors.pageCount) pantallas" : names
  }
}

public final class AnnouncementsStepView: LiveView, ServiceStepView {
  private let context: AppContext
  private let marks: MarkGroupView
  private let form: AnnouncementForm
  private let isVisitorsOpen = Store(false)
  private let offeringHolder = FlippedView()

  public init(context: AppContext) {
    self.context = context
    marks = MarkGroupView(marks: context.marks)
    form = AnnouncementForm(context: context)
    super.init(frame: .zero)
    offeringHolder.translatesAutoresizingMaskIntoConstraints = false
    let offering = offeringAnnouncement.toProjectable()
    _ = marks.pin(
      stretchedColumn([
        form, gap(18), MarkFrame(marks: context.marks, id: offering.origin, child: offeringHolder), gap(Spacing.small),
        MarkFrame(marks: context.marks, id: Visitors.origin, child: VisitorsCard(context: context, isOpen: isVisitorsOpen)),
        gap(Spacing.small), ServiceItemListView(context: context, section: .announcements),
      ]))
    _ = pin(marks)
    let refresh: () -> Void = { [weak self] in self?.refresh() }
    onChange(context.servicePlan.store, refresh)
    watch(context.projection.store) { [weak self] state in self?.showOffering(isLiveIn(state, offering.origin)) }
    refresh()
  }

  public required init?(coder: NSCoder) { nil }

  public var searchTarget: NSView? { form.focusTarget }

  private var shownOfferingLive: Bool?

  private func showOffering(_ isLive: Bool) {
    guard isLive != shownOfferingLive else { return }
    shownOfferingLive = isLive
    let offering = offeringAnnouncement.toProjectable()
    offeringHolder.removeAllSubviews()
    _ = offeringHolder.pin(
      ServiceRowView(
        context: context, title: offering.title, isLive: isLive, content: offering, leading: announcementIcon(isOffering: true),
        note: "Siempre", identifier: "plan-offering"))
  }

  private func refresh() {
    let context = self.context
    let offering = offeringAnnouncement.toProjectable()
    let visitors = context.servicePlan.state.plan.visitors.toProjectable()
    let hasNames = !visitors.fragments.isEmpty
    let open: () -> Void = { [weak self] in self?.isVisitorsOpen.set(true) }
    marks.group.show(
      [
        Markable(
          id: offering.origin, onProject: { [weak context] in _ = context?.playOrStop(offering, stopsWhenLive: true) },
          onProjectTo: { [weak context] in _ = context?.chooseAndProject(offering) }),
        Markable(
          id: visitors.origin, onOpen: { [weak self] in guard let self = self else { return }; self.isVisitorsOpen.set(!self.isVisitorsOpen.value) },
          onProject: hasNames ? { [weak context] in _ = context?.playOrStop(visitors, stopsWhenLive: true) } : open,
          onProjectTo: hasNames ? { [weak context] in _ = context?.chooseAndProject(visitors) } : open),
      ] + markableItems(context, .announcements))
  }
}
