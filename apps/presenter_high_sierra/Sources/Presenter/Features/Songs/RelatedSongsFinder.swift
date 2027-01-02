import Core
import Foundation

public final class RelatedSongsFinder {
  private let queue = DispatchQueue(label: "related-songs", qos: .utility)
  private var known: [String: ComparableSong] = [:]
  private var songs: [ComparableSong] = []
  private var subscription: Subscription?
  private var waiting: [(String, (([RelatedSong]) -> Void))] = []
  private var isReady = false

  public init(repository: SongRepository) {
    subscription = repository.search("") { [weak self] result in
      guard case .success(let matches) = result else { return }
      DispatchQueue.main.async { self?.refresh(matches) }
    }
  }

  public func related(_ songId: String, _ handle: @escaping ([RelatedSong]) -> Void) {
    guard isReady else {
      waiting.append((songId, handle))
      return
    }
    let all = songs
    queue.async {
      guard let open = all.first(where: { $0.song.id == songId }) else {
        return DispatchQueue.main.async { handle([]) }
      }
      let overlaps = all.compactMap { open.overlapWith($0) }
      let ranked = rankRelated(open, overlaps, songCount: all.count)
      DispatchQueue.main.async { handle(ranked) }
    }
  }

  private func refresh(_ matches: [SongMatch]) {
    var current: [String: ComparableSong] = [:]
    var ordered: [ComparableSong] = []
    for match in matches {
      let before = known[match.song.id]
      let comparable = before.map { $0.song == match.song ? $0 : ComparableSong(match.song) } ?? ComparableSong(match.song)
      current[match.song.id] = comparable
      ordered.append(comparable)
    }
    known = current
    songs = ordered
    isReady = true
    let pending = waiting
    waiting = []
    pending.forEach { related($0.0, $0.1) }
  }
}
