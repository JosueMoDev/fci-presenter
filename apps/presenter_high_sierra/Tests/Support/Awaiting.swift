import Core
import XCTest

struct NeverFinished: Error {}

extension XCTestCase {
  func awaited<Value>(_ deferred: Deferred<Value>, timeout: TimeInterval = 5, file: StaticString = #filePath, line: UInt = #line) throws
    -> Value
  {
    let done = expectation(description: "deferred")
    var outcome: Result<Value, Error>?
    deferred.whenDone {
      outcome = $0
      done.fulfill()
    }
    wait(for: [done], timeout: timeout)
    guard let finished = outcome else { throw NeverFinished() }
    return try finished.get()
  }
}

struct StorageDown: Error {}

extension XCTestCase {
  func values<Value>(_ count: Int, timeout: TimeInterval = 5, from listen: (@escaping (Value) -> Void) -> Subscription, while act: () -> Void = {})
    throws -> [Value]
  {
    let done = expectation(description: "values")
    var received: [Value] = []
    let subscription = listen { value in
      guard received.count < count else { return }
      received.append(value)
      if received.count == count { done.fulfill() }
    }
    act()
    wait(for: [done], timeout: timeout)
    subscription.cancel()
    guard received.count == count else { throw NeverFinished() }
    return received
  }

  func first<Value>(_ feed: Feed<Value>, timeout: TimeInterval = 5) throws -> Value {
    guard let value = try values(1, timeout: timeout, from: feed.listen).first else { throw NeverFinished() }
    return value
  }

  func firstSearch(_ songs: SongRepository, _ query: String) throws -> [SongMatch] {
    let results: [Result<[SongMatch], Error>] = try values(1, from: { songs.search(query, $0) })
    guard let result = results.first else { throw NeverFinished() }
    return try result.get()
  }
}

func temporaryFolder(_ prefix: String) -> URL {
  let root = ProcessInfo.processInfo.environment["TMPDIR"].map { URL(fileURLWithPath: $0) } ?? FileManager.default.temporaryDirectory
  let folder = root.appendingPathComponent("\(prefix)-\(UUID().uuidString)")
  try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
  return folder
}
