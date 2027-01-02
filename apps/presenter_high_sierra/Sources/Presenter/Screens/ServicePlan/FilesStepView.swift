import AppKit
import Core

public final class FileCardsView: LiveView {
  private static let minCardWidth: CGFloat = 240

  private let context: AppContext
  private var lastKey: String?

  public init(context: AppContext) {
    self.context = context
    super.init(frame: .zero)
    let refresh: () -> Void = { [weak self] in self?.rebuild() }
    onChange(context.servicePlan.store, refresh)
    onChange(context.projection.store, refresh)
  }

  public required init?(coder: NSCoder) { nil }

  public override func layout() {
    super.layout()
    rebuild()
  }

  private func rebuild() {
    let width = bounds.width
    guard width > 0 else { return }
    let items = context.servicePlan.state.plan.itemsIn(.files)
    let gapSize = Spacing.medium
    let fitting = Int(((width + gapSize) / (FileCardsView.minCardWidth + gapSize)).rounded(.down))
    let columns = min(max(fitting, 1), items.count < 2 ? 2 : 4)
    let state = context.projection.state
    let key = "\(columns)#" + items.map { "\($0.content.hashValue)|\(isLiveIn(state, $0.content.origin))" }.joined(separator: ";")
    guard key != lastKey else { return }
    lastKey = key
    removeAllSubviews()
    guard !items.isEmpty else {
      _ = pin(AppLabel("Todavía no hay archivos en este servicio.", font: AppFont.body, color: { $0.mutedText }))
      return
    }
    let context = self.context
    let cards: [NSView] = items.enumerated().map { index, item in
      let card = FileCardView(
        context: context, content: item.content, isLive: isLiveIn(state, item.content.origin), identifier: "plan-files-\(index)",
        onOpen: { [weak context] in _ = context?.openItem(item.content) },
        onRemove: { [weak context] in context?.removeItem(item, index) })
      return MarkFrame(marks: context.marks, id: item.content.origin, child: card)
    }
    var rows: [NSView] = []
    var start = 0
    while start < cards.count {
      var line = Array(cards[start..<min(start + columns, cards.count)])
      while line.count < columns { line.append(FlippedView()) }
      let stack = NSStackView(views: line)
      stack.distribution = .fillEqually
      stack.alignment = .top
      stack.spacing = gapSize
      stack.translatesAutoresizingMaskIntoConstraints = false
      rows.append(stack)
      start += columns
    }
    _ = pin(stretchedColumn(rows, spacing: gapSize))
  }
}

public final class FilesStepView: LiveView, ServiceStepView {
  private let context: AppContext
  private let marks: MarkGroupView
  private let drop = FileDropArea()
  private let dropBox = BoxView { _ in BoxLook() }
  private let dropText = AppLabel("Arrastra aquí un PDF, fotos o videos", font: AppFont.body, lines: 0)
  private let addButton: AppButton
  private let loading = LoadingLine()
  private let convertingHolder = FlippedView()
  private let rejectedHolder = FlippedView()
  private var isOver = false

  public init(context: AppContext) {
    self.context = context
    marks = MarkGroupView(marks: context.marks)
    addButton = AppButton("Agregar archivo", kind: .filled, icon: .add)
    super.init(frame: .zero)
    addButton.setAccessibilityIdentifier("add-files")
    addButton.onPress = { [weak self] in self?.pick() }
    dropText.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    _ = dropBox.pin(row([dropText, spacer(), addButton], spacing: Spacing.medium), Insets.all(Spacing.large))
    convertingHolder.translatesAutoresizingMaskIntoConstraints = false
    rejectedHolder.translatesAutoresizingMaskIntoConstraints = false
    _ = marks.pin(
      stretchedColumn([dropBox, loading, convertingHolder, rejectedHolder, FileCardsView(context: context)], spacing: Spacing.medium))
    _ = drop.pin(marks)
    _ = pin(drop)
    drop.onOverChange = { [weak self] over in
      self?.isOver = over
      self?.refreshDropBox()
    }
    drop.onDrop = { [weak context] urls in context?.fileImport.add(urls) }
    refreshDropBox()
    watch(context.fileImport.store) { [weak self] files in self?.show(files) }
    watch(context.servicePlan.store) { [weak self] _ in
      guard let self = self else { return }
      self.marks.group.show(markableItems(self.context, .files))
    }
  }

  public required init?(coder: NSCoder) { nil }

  public var searchTarget: NSView? { addButton }

  private func refreshDropBox() {
    let over = isOver
    dropBox.look = { palette in
      var look = BoxLook(fill: over ? palette.accentSurface : nil, border: over ? palette.accent : palette.fieldBorder, radius: Spacing.panelRadius)
      look.isDashed = true
      return look
    }
    dropText.setText(over ? "Suelta aquí los archivos" : "Arrastra aquí un PDF, fotos o videos")
  }

  private var shownConverting: UnplayableVideo?
  private var shownRejected: [RejectedFile]?

  private func show(_ files: FileImport) {
    drop.isEnabled = !files.isBusy
    addButton.isEnabled = !files.isBusy
    loading.isLoading = files.isBusy
    loading.isHidden = !files.isBusy
    if files.converting.first != shownConverting {
      shownConverting = files.converting.first
      convertingHolder.removeAllSubviews()
      convertingHolder.isHidden = shownConverting == nil
      if let video = shownConverting { _ = convertingHolder.pin(converting(video)) }
    }
    guard files.rejected != shownRejected else { return }
    shownRejected = files.rejected
    rejectedHolder.removeAllSubviews()
    rejectedHolder.isHidden = files.rejected.isEmpty
    guard !files.rejected.isEmpty else { return }
    _ = rejectedHolder.pin(rejected(files.rejected))
  }

  private func converting(_ video: UnplayableVideo) -> NSView {
    let spinner = NSProgressIndicator()
    spinner.style = .spinning
    spinner.controlSize = .small
    spinner.translatesAutoresizingMaskIntoConstraints = false
    spinner.startAnimation(nil)
    let text = AppLabel("Convirtiendo \(video.name)…", font: AppFont.body, lines: 0)
    NSAccessibility.post(element: text, notification: .announcementRequested, userInfo: [.announcement: text.stringValue])
    let cancel = AppButton("Cancelar", kind: .outlined) { [weak self] in self?.context.fileImport.cancelConversion() }
    return row([spinner.fixed(width: 18, height: 18), text, spacer(), cancel], spacing: Spacing.medium)
  }

  private func rejected(_ files: [RejectedFile]) -> NSView {
    let text = AppLabel((["No se pudo agregar:"] + files.map(rejectedFileText)).joined(separator: "\n"), font: AppFont.body, lines: 0)
    text.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    NSAccessibility.post(element: text, notification: .announcementRequested, userInfo: [.announcement: text.stringValue])
    let close = AppButton("", kind: .icon, icon: .close) { [weak self] in self?.context.fileImport.dismiss() }
    close.toolTip = "Cerrar aviso"
    close.setAccessibilityLabel("Cerrar aviso")
    return row([text, spacer(), close], spacing: 0, alignment: .top)
  }

  private func pick() {
    pickFiles(in: window).onValue { [weak self] urls in self?.context.fileImport.add(urls) }
  }
}
