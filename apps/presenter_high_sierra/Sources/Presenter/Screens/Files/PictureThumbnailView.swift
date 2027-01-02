import AppKit
import Core

public final class PictureThumbnailView: NSView {
  private let cache: PictureCache
  private let imageLayer = CALayer()
  private let notice = AppLabel("No se encuentra", font: AppFont.regular(13), color: { _ in .white })
  private var picture: Core.Picture?

  public init(cache: PictureCache) {
    self.cache = cache
    super.init(frame: .zero)
    translatesAutoresizingMaskIntoConstraints = false
    wantsLayer = true
    layer?.backgroundColor = OutputStyle.black.cgColor
    imageLayer.contentsGravity = .resizeAspect
    layer?.addSublayer(imageLayer)
    notice.alignment = .center
    notice.isHidden = true
    addSubview(notice)
    NSLayoutConstraint.activate([
      heightAnchor.constraint(equalTo: widthAnchor, multiplier: 9.0 / 16.0),
      notice.centerXAnchor.constraint(equalTo: centerXAnchor), notice.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
  }

  public required init?(coder: NSCoder) { nil }

  public override func layout() {
    super.layout()
    withoutAnimation { imageLayer.frame = bounds }
  }

  public func show(_ wanted: Core.Picture) {
    guard wanted != picture else { return }
    picture = wanted
    imageLayer.contents = nil
    notice.isHidden = true
    cache.load(wanted) { [weak self] in self?.picture == wanted }.onValue { [weak self] image in
      guard let self = self, self.picture == wanted else { return }
      self.imageLayer.contents = image
      self.notice.isHidden = image != nil
    }
  }
}
