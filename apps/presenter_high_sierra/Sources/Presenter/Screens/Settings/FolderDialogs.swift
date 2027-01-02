import AppKit
import Core

private final class FolderRouteStop: NSView, PaletteObserver {
  private let isLast: Bool

  init(label: String, path: String, isLast: Bool) {
    self.isLast = isLast
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    let name = AppLabel(label, font: AppFont.regular(14), color: { $0.mutedText }).fixed(width: 34)
    let shown = AppLabel(path, font: isLast ? AppFont.medium(14) : AppFont.regular(14), color: { isLast ? $0.text : $0.mutedText }, lines: 0)
    shown.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    _ = pin(row([gap(10 + 15), name, shown], spacing: 0, alignment: .top), Insets(top: 0, left: 0, bottom: isLast ? 0 : 14, right: 0))
  }

  required init?(coder: NSCoder) { nil }

  override var isFlipped: Bool { true }

  func paletteDidChange() { needsDisplay = true }

  override func draw(_ dirtyRect: NSRect) {
    let dot = NSRect(x: 0, y: 5, width: 10, height: 10)
    if isLast {
      palette.accent.setFill()
      NSBezierPath(ovalIn: dot).fill()
      return
    }
    palette.border.setFill()
    NSRect(x: 4, y: 20, width: 2, height: bounds.height - 20).fill()
    palette.mutedText.setStroke()
    let ring = NSBezierPath(ovalIn: dot.insetBy(dx: 1, dy: 1))
    ring.lineWidth = 2
    ring.stroke()
  }
}

public func folderRoute(from: String, to: String) -> NSView {
  BoxView.inset(
    stretchedColumn([FolderRouteStop(label: "De", path: from, isLast: false), FolderRouteStop(label: "A", path: to, isLast: true)]))
}

public func askToMoveFolder(in window: NSWindow?, from: AssetFolderStatus, to: AssetFolderStatus) -> Deferred<Bool> {
  Deferred { finish in
    var sheet: QuestionSheet?
    var answered = false
    let answer = { (value: Bool) in
      guard !answered else { return }
      answered = true
      sheet?.close { finish(.success(value)) }
      sheet = nil
    }
    let cancel = AppButton("Cancelar", kind: .outlined) { answer(false) }
    let move = AppButton("Mover", kind: .filled) { answer(true) }
    let created = QuestionSheet(
      icon: .folderMove, title: "Mover la carpeta de recursos", detail: from.fileCount == 1 ? "1 archivo" : "\(from.fileCount) archivos",
      content: folderRoute(from: from.path, to: to.path), actions: [cancel, move])
    created.onCancel = { answer(false) }
    sheet = created
    created.present(over: window, palette: (window as? PaletteHost)?.palette ?? .dark)
    created.initialFirstResponder = cancel
    _ = created.makeFirstResponder(cancel)
  }
}

private final class MovingSheet: PaletteWindow {
  let flame = FlameView(label: "Moviendo las imágenes")

  init(size: NSSize) {
    super.init(contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless], backing: .buffered, defer: true)
    let root = QuestionRoot()
    root.pin(flame)
    contentView = root
  }

  override func cancelOperation(_ sender: Any?) {}
}

public func showMoving(in window: NSWindow?, _ move: @escaping (@escaping (Double) -> Void) -> Deferred<MoveOutcome>) -> Deferred<MoveOutcome> {
  Deferred { finish in
    let sheet = MovingSheet(size: window?.contentView?.bounds.size ?? NSSize(width: 800, height: 600))
    sheet.usePalette((window as? PaletteHost)?.palette ?? .dark)
    if let window = window { window.beginSheet(sheet) { _ in } } else {
      sheet.center()
      sheet.makeKeyAndOrderFront(nil)
    }
    let advance = { [weak sheet] (progress: Double) in
      DispatchQueue.main.async { sheet?.flame.show(progress: progress) }
    }
    move(advance).whenDone { outcome in
      let result = (try? outcome.get()) ?? .failed
      sheet.flame.show(progress: 1)
      DispatchQueue.main.asyncAfter(deadline: .now() + LoadingFlame.fillTime) {
        if let parent = sheet.sheetParent { parent.endSheet(sheet) } else { sheet.orderOut(nil) }
        finish(.success(result))
      }
    }
  }
}
