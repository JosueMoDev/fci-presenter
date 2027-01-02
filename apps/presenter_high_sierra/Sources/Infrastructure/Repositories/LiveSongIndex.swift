import Core

final class LiveSongIndex {
  private let readSongs: () -> Deferred<[Song]>
  private let changes = Feed<Result<SongIndex, Error>>()
  private var latest: SongIndex?
  private var pending: Deferred<Void>?
  private var isUsed = false

  init(_ readSongs: @escaping () -> Deferred<[Song]>) {
    self.readSongs = readSongs
  }

  func watch(_ listener: @escaping (Result<SongIndex, Error>) -> Void) -> Subscription {
    if let latest = latest { listener(.success(latest)) }
    let subscription = changes.listen(listener)
    isUsed = true
    if latest == nil && pending == nil { _ = refresh() }
    return subscription
  }

  func refreshIfUsed() -> Deferred<Void> { isUsed ? refresh() : .value(()) }

  func refresh() -> Deferred<Void> {
    let previous = pending ?? .value(())
    var next: Deferred<Void>?
    let created = previous.recover { _ in () }.then { [weak self] _ -> Deferred<Void> in
      self?.load() ?? .value(())
    }
    next = created
    created.whenDone { [weak self] _ in
      if let pending = self?.pending, pending === next { self?.pending = nil }
    }
    pending = created
    return created
  }

  private func load() -> Deferred<Void> {
    readSongs().then { [weak self] songs -> Deferred<SongIndex> in
      let base = self?.latest ?? .empty
      return Deferred.on(.global(qos: .userInitiated)) { base.updated(songs) }
    }.map { [weak self] index in
      self?.latest = index
      self?.changes.send(.success(index))
    }.recover { [weak self] error in
      self?.latest = nil
      self?.changes.send(.failure(error))
    }
  }
}
