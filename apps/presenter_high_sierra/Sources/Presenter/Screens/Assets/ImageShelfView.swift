import AppKit
import Core

public func storedThumbnail(_ image: StoredImage, width: CGFloat) -> Deferred<CGImage?> {
  Deferred.on(.global(qos: .userInitiated)) {
    PictureCodec.decode(try Data(contentsOf: URL(fileURLWithPath: image.path)), within: CGSize(width: width, height: width * 4))
  }.recover { _ in nil }
}

public final class ImageTileView: NSControl, PaletteObserver {
  private static let thumbnailWidth: CGFloat = 440
  private let onUse: () -> Void
  private let isAccented: Bool
  private let picture = NSView()
  private let imageLayer = CALayer()
  private let failure = AppLabel("No se puede abrir", font: AppFont.body)

  public init(image: StoredImage, isInUse: Bool, isMarked: Bool?, lock: String?, onUse: @escaping () -> Void, onDelete: @escaping () -> Void) {
    self.onUse = onUse
    isAccented = isMarked ?? isInUse
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    wantsLayer = true
    layer?.cornerRadius = Spacing.controlRadius
    layer?.masksToBounds = true
    setAccessibilityElement(true)
    setAccessibilityRole(isMarked == nil ? .button : .checkBox)
    setAccessibilityIdentifier("image-\(image.name)")
    setAccessibilityLabel(image.name)
    if let marked = isMarked { setAccessibilityValue(marked ? "1" : "0") }
    picture.translatesAutoresizingMaskIntoConstraints = false
    picture.wantsLayer = true
    imageLayer.contentsGravity = .resizeAspectFill
    imageLayer.masksToBounds = true
    picture.layer?.addSublayer(imageLayer)
    failure.isHidden = true
    picture.addSubview(failure)
    failure.centerXAnchor.constraint(equalTo: picture.centerXAnchor).isActive = true
    failure.centerYAnchor.constraint(equalTo: picture.centerYAnchor).isActive = true
    if isMarked ?? false {
      let badge = BoxView { BoxLook(fill: $0.accent, radius: 14) }.fixed(width: 28, height: 28)
      let check = IconView(.check, size: 18, color: { _ in .white })
      badge.addSubview(check)
      check.centerXAnchor.constraint(equalTo: badge.centerXAnchor).isActive = true
      check.centerYAnchor.constraint(equalTo: badge.centerYAnchor).isActive = true
      picture.addSubview(badge)
      badge.topAnchor.constraint(equalTo: picture.topAnchor, constant: Spacing.small).isActive = true
      badge.trailingAnchor.constraint(equalTo: picture.trailingAnchor, constant: -Spacing.small).isActive = true
    }
    let name = AppLabel(image.name, font: AppFont.regular(12))
    name.lineBreakMode = .byTruncatingTail
    name.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    let delete = AppButton("", kind: .icon, icon: .trash, onPress: onDelete)
    delete.look = { palette in
      var look = ButtonLook.of(.icon, palette)
      look.height = 32
      look.minWidth = 32
      look.iconSize = 18
      return look
    }
    delete.toolTip = lock ?? "Borrar"
    delete.setAccessibilityLabel(lock ?? "Borrar")
    delete.isEnabled = lock == nil
    let caption = row([gap(Spacing.small), name, spacer(), delete], spacing: 0)
    _ = pin(stretchedColumn([picture, caption]))
    storedThumbnail(image, width: ImageTileView.thumbnailWidth).onValue { [weak self] loaded in
      self?.imageLayer.contents = loaded
      self?.failure.isHidden = loaded != nil
    }
  }

  public required init?(coder: NSCoder) { nil }

  public override var isFlipped: Bool { true }

  public override var acceptsFirstResponder: Bool { true }

  public override var canBecomeKeyView: Bool { true }

  public func paletteDidChange() { needsDisplay = true }

  public override func layout() {
    super.layout()
    withoutAnimation { imageLayer.frame = picture.bounds }
  }

  public override func draw(_ dirtyRect: NSRect) {
    palette.raised.setFill()
    bounds.fill()
  }

  public override func viewWillDraw() {
    super.viewWillDraw()
    layer?.borderWidth = 2
    layer?.borderColor = (isAccented ? palette.accent : palette.border).cgColor
  }

  public override func mouseDown(with event: NSEvent) {}

  public override func mouseUp(with event: NSEvent) {
    if bounds.contains(convert(event.locationInWindow, from: nil)) { onUse() }
  }

  public override func keyDown(with event: NSEvent) {
    if [KeyCode.enter, KeyCode.numpadEnter, KeyCode.space].contains(event.keyCode) && KeyboardState.hasNoModifier(event) {
      if !event.isARepeat { onUse() }
      return
    }
    super.keyDown(with: event)
  }

  public override func accessibilityPerformPress() -> Bool {
    onUse()
    return true
  }
}

private final class TileGridView: FlippedView {
  private static let maxTileWidth: CGFloat = 220
  private static let aspectRatio: CGFloat = 1.35
  private var tiles: [NSView] = []
  private var height: NSLayoutConstraint?
  private var lastWidth: CGFloat = -1

  override init(frame: NSRect) {
    super.init(frame: frame)
    translatesAutoresizingMaskIntoConstraints = false
    let constraint = heightAnchor.constraint(equalToConstant: 0)
    constraint.isActive = true
    height = constraint
  }

  required init?(coder: NSCoder) { nil }

  func show(_ next: [NSView]) {
    tiles.forEach { $0.removeFromSuperview() }
    tiles = next
    for tile in tiles {
      tile.translatesAutoresizingMaskIntoConstraints = true
      addSubview(tile)
    }
    lastWidth = -1
    needsLayout = true
  }

  override func layout() {
    super.layout()
    let width = bounds.width
    guard width > 0 else { return }
    let spacing = Spacing.medium
    let columns = max(1, Int(((width + spacing) / (TileGridView.maxTileWidth + spacing)).rounded(.up)))
    let tileWidth = (width - spacing * CGFloat(columns - 1)) / CGFloat(columns)
    let tileHeight = tileWidth / TileGridView.aspectRatio
    for (index, tile) in tiles.enumerated() {
      let x = CGFloat(index % columns) * (tileWidth + spacing)
      let y = CGFloat(index / columns) * (tileHeight + spacing)
      tile.frame = NSRect(x: x, y: y, width: tileWidth, height: tileHeight)
    }
    let rows = (tiles.count + columns - 1) / columns
    let total = rows == 0 ? 0 : CGFloat(rows) * tileHeight + CGFloat(rows - 1) * spacing
    if height?.constant != total { height?.constant = total }
    lastWidth = width
  }
}

public final class ImageShelfView: LiveView {
  public var marked: Set<String>? { didSet { if marked != oldValue { refresh() } } }
  public var isAddEnabled = true { didSet { if isAddEnabled != oldValue { refresh() } } }
  private let context: AppContext
  private let onUse: (StoredImage) -> Void
  private let onDelete: (StoredImage) -> Void
  private let onAdd: () -> Void
  private let footer: (AppButton, [String]) -> NSView
  private var titles: [String: String] = [:]
  private var asked: Set<String> = []

  public init(
    context: AppContext, marked: Set<String>?, onUse: @escaping (StoredImage) -> Void, onDelete: @escaping (StoredImage) -> Void,
    onAdd: @escaping () -> Void, footer: @escaping (AppButton, [String]) -> NSView
  ) {
    self.context = context
    self.marked = marked
    self.onUse = onUse
    self.onDelete = onDelete
    self.onAdd = onAdd
    self.footer = footer
    super.init(frame: .zero)
    let refresh: () -> Void = { [weak self] in self?.refresh() }
    onChange(context.gallery.store, refresh)
    onChange(context.gallery.isLoading, refresh)
    onChange(context.backgroundImage.store, refresh)
    onChange(context.backgroundGroup.store, refresh)
    onChange(context.songBackgrounds.store, refresh)
    context.gallery.load()
    refresh()
  }

  public required init?(coder: NSCoder) { nil }

  public func refresh() {
    removeAllSubviews()
    guard let images = context.gallery.store.value else {
      let center: NSView
      if context.gallery.isLoading.value {
        let spinner = NSProgressIndicator()
        spinner.style = .spinning
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.startAnimation(nil)
        center = spinner
      } else {
        center = AppLabel("La carpeta de imágenes no está disponible. Revísala en Ajustes.", font: AppFont.body, lines: 0)
      }
      _ = pin(centered(center))
      return
    }
    let add = AppButton("Agregar imágenes", kind: .filled, icon: .add) { [weak self] in self?.onAdd() }
    add.isEnabled = isAddEnabled
    guard !images.isEmpty else {
      _ = pin(centered(column([AppLabel("Todavía no hay imágenes.", font: AppFont.body), add], spacing: Spacing.medium, alignment: .centerX)))
      return
    }
    let inUse = self.inUse
    let songs = songsByImage
    let tiles: [NSView] = images.map { image in
      let isInUse = inUse.contains(image.name)
      return ImageTileView(
        image: image, isInUse: isInUse, isMarked: marked.map { $0.contains(image.name) },
        lock: isInUse ? "Está en uso. Elige otro fondo para borrarla" : lockOf(songs[image.name]),
        onUse: { [weak self] in self?.onUse(image) }, onDelete: { [weak self] in self?.onDelete(image) })
    }
    let grid = TileGridView()
    grid.show(tiles)
    let scroll = hiddenScroll(grid)
    let chosen = images.filter { marked?.contains($0.name) ?? false }.map { $0.name }
    _ = pin(stretchedColumn([scroll, footer(add, chosen)], spacing: Spacing.medium))
  }

  private func centered(_ view: NSView) -> NSView {
    let holder = FlippedView()
    holder.translatesAutoresizingMaskIntoConstraints = false
    holder.addSubview(view)
    NSLayoutConstraint.activate([
      view.centerXAnchor.constraint(equalTo: holder.centerXAnchor), view.centerYAnchor.constraint(equalTo: holder.centerYAnchor),
      view.widthAnchor.constraint(lessThanOrEqualTo: holder.widthAnchor),
    ])
    return holder
  }

  private var inUse: Set<String> {
    var names: Set<String> = []
    if let background = context.backgroundImage.store.value, background.image != nil { names.insert(background.name) }
    names.formUnion(context.backgroundGroup.state?.images ?? [])
    return names
  }

  private var songsByImage: [String: String] {
    var songs: [String: String] = [:]
    for (songId, background) in context.songBackgrounds.state {
      for name in background.imageNames { songs[name] = songId }
    }
    return songs
  }

  private func lockOf(_ songId: String?) -> String? {
    guard let songId = songId else { return nil }
    if !asked.contains(songId) {
      asked.insert(songId)
      context.ports.songs.find(songId).onValue { [weak self] song in
        guard let self = self, let title = song?.title else { return }
        self.titles[songId] = title
        self.refresh()
      }
    }
    return titles[songId].map { "La usa «\($0)». Cambia su fondo para borrarla" } ?? "La usa una canción. Cambia su fondo para borrarla"
  }
}
