import AVFoundation
import Core

public struct VideoMoment: Equatable {
  public var position: TimeInterval = 0
  public var duration: TimeInterval = 0
  public var isPlaying = false
  public var hasEnded = false

  public init() {}
}

public final class VideoClip {
  private static let longestWait: TimeInterval = 10

  public let player: AVPlayer
  public let moment = Store(VideoMoment())
  private var timeObserver: Any?
  private var observers: [NSObjectProtocol] = []
  private var rateObservation: NSKeyValueObservation?
  private var statusObservation: NSKeyValueObservation?

  private init(_ player: AVPlayer) {
    self.player = player
    player.actionAtItemEnd = .pause
    let interval = CMTime(seconds: 0.25, preferredTimescale: 600)
    timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] _ in self?.update() }
    if let item = player.currentItem {
      observers.append(
        NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main) {
          [weak self] _ in self?.update(hasEnded: true)
        })
      observers.append(
        NotificationCenter.default.addObserver(forName: .AVPlayerItemFailedToPlayToEndTime, object: item, queue: .main) {
          [weak self] _ in self?.update(hasEnded: true)
        })
    }
    rateObservation = player.observe(\.rate) { [weak self] _, _ in DispatchQueue.main.async { self?.update() } }
    update()
  }

  deinit { dispose() }

  public static func open(_ address: URL) -> Deferred<VideoClip?> {
    let asset = AVURLAsset(url: address)
    return Deferred<Bool> { finish in
      asset.loadValuesAsynchronously(forKeys: ["playable", "tracks", "duration"]) {
        var error: NSError?
        let isLoaded = asset.statusOfValue(forKey: "tracks", error: &error) == .loaded
        let hasImage = isLoaded && asset.isPlayable && !asset.tracks(withMediaType: .video).isEmpty
          && asset.duration.seconds > 0
        DispatchQueue.main.async { finish(.success(hasImage)) }
      }
    }.timeout(longestWait).recover { _ in false }.map { hasImage in
      guard hasImage else {
        asset.cancelLoading()
        return nil
      }
      return VideoClip(AVPlayer(playerItem: AVPlayerItem(asset: asset)))
    }
  }

  public var aspectRatio: CGFloat {
    guard let track = player.currentItem?.asset.tracks(withMediaType: .video).first else { return 16 / 9 }
    let size = track.naturalSize.applying(track.preferredTransform)
    let width = abs(size.width)
    let height = abs(size.height)
    return height > 0 ? width / height : 16 / 9
  }

  public func play() {
    if moment.value.hasEnded { player.seek(to: .zero) }
    player.play()
  }

  public func pause() { player.pause() }

  public func seekTo(_ seconds: TimeInterval) {
    player.seek(to: CMTime(seconds: seconds, preferredTimescale: 600), toleranceBefore: .zero, toleranceAfter: .zero) {
      [weak self] _ in DispatchQueue.main.async { self?.update() }
    }
  }

  public func setVolume(_ volume: Double) { player.volume = Float(volume) }

  public func dispose() {
    if let observer = timeObserver { player.removeTimeObserver(observer) }
    timeObserver = nil
    observers.forEach { NotificationCenter.default.removeObserver($0) }
    observers = []
    rateObservation = nil
    statusObservation = nil
    player.pause()
  }

  private func update(hasEnded: Bool = false) {
    var next = VideoMoment()
    let duration = player.currentItem?.duration.seconds ?? 0
    next.duration = duration.isFinite ? duration : 0
    let position = player.currentTime().seconds
    next.position = position.isFinite ? position : 0
    next.isPlaying = player.rate != 0
    let failed = player.currentItem?.status == .failed
    next.hasEnded = hasEnded || failed || (moment.value.hasEnded && !next.isPlaying && next.position >= next.duration)
    if next != moment.value { moment.set(next) }
  }
}

public func videoTimeText(_ time: TimeInterval) -> String {
  let total = Int(max(0, time))
  let hours = total / 3600
  let minutes = (total / 60) % 60
  let seconds = String(format: "%02d", total % 60)
  return hours > 0 ? "\(hours):\(String(format: "%02d", minutes)):\(seconds)" : "\(minutes):\(seconds)"
}
