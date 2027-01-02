import CoreVideo
import Foundation
import QuartzCore

public final class FrameTicker {
  private var link: CVDisplayLink?
  private let onFrame: (CFTimeInterval) -> Void
  private let pending = PendingFlag()
  private var displayId: CGDirectDisplayID

  public init(displayId: CGDirectDisplayID = CGMainDisplayID(), onFrame: @escaping (CFTimeInterval) -> Void) {
    self.displayId = displayId
    self.onFrame = onFrame
  }

  deinit { stop() }

  public var isRunning: Bool { link.map { CVDisplayLinkIsRunning($0) } ?? false }

  public func use(displayId: CGDirectDisplayID) {
    guard displayId != self.displayId else { return }
    self.displayId = displayId
    if let link = link { CVDisplayLinkSetCurrentCGDisplay(link, displayId) }
  }

  public func start() {
    if link == nil { link = makeLink() }
    guard let link = link, !CVDisplayLinkIsRunning(link) else { return }
    CVDisplayLinkStart(link)
  }

  public func stop() {
    guard let link = link, CVDisplayLinkIsRunning(link) else { return }
    CVDisplayLinkStop(link)
  }

  private func makeLink() -> CVDisplayLink? {
    var created: CVDisplayLink?
    guard CVDisplayLinkCreateWithCGDisplay(displayId, &created) == kCVReturnSuccess, let link = created else { return nil }
    let pending = self.pending
    CVDisplayLinkSetOutputHandler(link) { [weak self] _, _, _, _, _ in
      guard pending.claim() else { return kCVReturnSuccess }
      DispatchQueue.main.async {
        pending.release()
        self?.onFrame(CACurrentMediaTime())
      }
      return kCVReturnSuccess
    }
    return link
  }
}

final class PendingFlag {
  private let lock = NSLock()
  private var isPending = false

  func claim() -> Bool {
    lock.lock()
    defer { lock.unlock() }
    if isPending { return false }
    isPending = true
    return true
  }

  func release() {
    lock.lock()
    isPending = false
    lock.unlock()
  }
}
