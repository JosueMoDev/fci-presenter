import AppKit
import Core

public func paceLabel(_ pace: BackgroundPace) -> String {
  switch pace {
  case .halfMinute: return "Cada 30 s"
  case .oneMinute: return "Cada 1 min"
  case .fiveMinutes: return "Cada 5 min"
  case .tenMinutes: return "Cada 10 min"
  case .eachSong: return "Con cada canción"
  case .eachLine: return "Con cada línea"
  }
}

public func pacePicker(_ paces: [BackgroundPace], selected: BackgroundPace, onSelect: @escaping (BackgroundPace) -> Void) -> NSView {
  let buttons: [NSView] = paces.map { pace in
    let button = ChoiceButton(paceLabel(pace), isSelected: pace == selected) { onSelect(pace) }
    button.setAccessibilityIdentifier("pace-\(pace.rawValue)")
    return button
  }
  return WrapView(spacing: Spacing.small, items: [AppLabel("Cambiar", font: AppFont.body)] + buttons)
}

public func pickImages(in window: NSWindow?) -> Deferred<[URL]> {
  Deferred { finish in
    let panel = NSOpenPanel()
    panel.allowsMultipleSelection = true
    panel.canChooseDirectories = false
    panel.allowedFileTypes = ["jpg", "jpeg", "png", "public.jpeg", "public.png"]
    panel.prompt = "Agregar"
    let done: (NSApplication.ModalResponse) -> Void = { response in finish(.success(response == .OK ? panel.urls : [])) }
    if let window = window { panel.beginSheetModal(for: window, completionHandler: done) } else { panel.begin(completionHandler: done) }
  }
}

public final class GalleryWork {
  public let statusView = FlippedView()
  public var onChange: (() -> Void)?
  public private(set) var isBusy = false
  private var message: String?
  private let context: AppContext
  private weak var window: NSWindow?

  public init(context: AppContext) {
    self.context = context
    statusView.translatesAutoresizingMaskIntoConstraints = false
    refresh()
  }

  public func attach(_ window: NSWindow) { self.window = window }

  public func addImages() {
    let gallery = context.gallery
    let window = self.window
    whileBusy {
      pickImages(in: window).then { files -> Deferred<String?> in
        guard !files.isEmpty else { return .value(nil) }
        return gallery.add(files).map { rejected in
          rejected.isEmpty
            ? nil : "No se pudo agregar: \(rejected.joined(separator: ", ")). Deben ser imágenes JPG o PNG que se puedan abrir."
        }
      }
    }
  }

  public func deleteImage(_ image: StoredImage) {
    let gallery = context.gallery
    askConfirmation(
      in: window, icon: .trash, title: "Borrar \(image.name)",
      message: "Se borra de la carpeta de la app. No se puede deshacer. La imagen original que agregaste no cambia.",
      confirmLabel: "Borrar"
    ).onValue { [weak self] isConfirmed in
      guard isConfirmed, let self = self, self.window != nil else { return }
      self.whileBusy { gallery.delete(image).map { $0 ? nil : "No se pudo borrar \(image.name)." } }
    }
  }

  public func whileBusy(_ action: () -> Deferred<String?>) {
    guard !isBusy else { return }
    isBusy = true
    message = nil
    refresh()
    action().whenDone { [weak self] outcome in
      guard let self = self else { return }
      self.isBusy = false
      switch outcome {
      case .success(let text): self.message = text
      case .failure: self.message = "No se pudo completar. Intenta de nuevo."
      }
      self.refresh()
    }
  }

  private func refresh() {
    statusView.removeAllSubviews()
    var parts: [NSView] = []
    if let message = message {
      let label = AppLabel(message, font: AppFont.body, lines: 0)
      NSAccessibility.post(element: label, notification: .announcementRequested, userInfo: [.announcement: message])
      parts.append(label)
    }
    if isBusy {
      let line = LoadingLine()
      line.isLoading = true
      parts.append(line)
    }
    statusView.isHidden = parts.isEmpty
    _ = statusView.pin(stretchedColumn(parts, spacing: Spacing.small))
    onChange?()
  }
}

public final class GallerySheet: PaletteWindow {
  private static let size = NSSize(width: 800, height: 600)
  public let body = FlippedView()
  private var isClosed = false
  private var onClose: (() -> Void)?

  public init(title: String, detail: String? = nil, status: NSView) {
    super.init(contentRect: NSRect(origin: .zero, size: GallerySheet.size), styleMask: [.titled], backing: .buffered, defer: true)
    setAccessibilityTitle(title)
    let root = QuestionRoot()
    var titles: [NSView] = [AppLabel(title, font: AppFont.semibold(16))]
    if let detail = detail {
      let label = AppLabel(detail, font: AppFont.body, color: { $0.mutedText })
      label.lineBreakMode = .byTruncatingTail
      label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
      titles.append(label)
    }
    let close = AppButton("", kind: .icon, icon: .close) { [weak self] in self?.close() }
    close.toolTip = "Cerrar"
    close.setAccessibilityLabel("Cerrar")
    let heading = column(titles, spacing: 0)
    heading.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    body.translatesAutoresizingMaskIntoConstraints = false
    root.pin(stretchedColumn([row([heading, spacer(), close], spacing: 0), body, status], spacing: Spacing.medium), Insets.all(Spacing.medium))
    root.widthAnchor.constraint(equalToConstant: GallerySheet.size.width).isActive = true
    root.heightAnchor.constraint(equalToConstant: GallerySheet.size.height).isActive = true
    contentView = root
  }

  public func present(over parent: NSWindow?, onClose: (() -> Void)? = nil) {
    self.onClose = onClose
    usePalette((parent as? PaletteHost)?.palette ?? .dark)
    if let parent = parent { parent.beginSheet(self) { _ in } } else {
      center()
      makeKeyAndOrderFront(nil)
    }
  }

  public override func cancelOperation(_ sender: Any?) { close() }

  public override func close() {
    guard !isClosed else { return }
    isClosed = true
    if let parent = sheetParent { parent.endSheet(self) } else { orderOut(nil) }
    onClose?()
    onClose = nil
  }
}
