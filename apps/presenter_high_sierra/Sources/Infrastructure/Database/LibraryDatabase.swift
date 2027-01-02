import Core
import Foundation

public final class LibraryDatabase {
  private let queue = DispatchQueue(label: "org.fraternidadcristiana.presenter.library")
  private let opening: () throws -> SQLiteConnection
  private var connection: SQLiteConnection?
  let changes = Feed<Set<LibraryTable>>()

  init(opening: @escaping () throws -> SQLiteConnection) {
    self.opening = opening
  }

  public static func inFile(_ path: String) -> LibraryDatabase {
    LibraryDatabase {
      try FileManager.default.createDirectory(
        atPath: (path as NSString).deletingLastPathComponent, withIntermediateDirectories: true)
      return try SQLiteConnection(path: path)
    }
  }

  public static func inMemory() -> LibraryDatabase {
    LibraryDatabase { try SQLiteConnection(path: ":memory:") }
  }

  func read<Value>(_ work: @escaping (SQLiteConnection) throws -> Value) -> Deferred<Value> {
    Deferred.on(queue) { [self] in try work(try open()) }
  }

  func write<Value>(_ tables: Set<LibraryTable>, _ work: @escaping (SQLiteConnection) throws -> Value)
    -> Deferred<Value>
  {
    let done = Deferred<Value>.on(queue) { [self] in
      let database = try open()
      return try database.transaction { try work(database) }
    }
    done.whenDone { [weak self] _ in self?.changes.send(tables) }
    return done
  }

  func writeNow(_ work: @escaping (SQLiteConnection) throws -> Void) throws {
    try queue.sync { try work(try open()) }
  }

  public func close() -> Deferred<Void> {
    Deferred.on(queue) { [self] in connection = nil }
  }

  private func open() throws -> SQLiteConnection {
    if let open = connection { return open }
    let opened = try opening()
    try LibraryMigration.prepare(opened)
    connection = opened
    return opened
  }
}

extension SQLiteConnection {
  func upsert(_ table: LibraryTable, keys: [String: SQLValue], values: [String: SQLValue]) throws {
    let keyNames = keys.keys.sorted()
    let valueNames = values.keys.sorted()
    let condition = keyNames.map { "\"\($0)\" = ?" }.joined(separator: " AND ")
    if !valueNames.isEmpty {
      try execute(
        "UPDATE \(table.rawValue) SET \(valueNames.map { "\"\($0)\" = ?" }.joined(separator: ", ")) WHERE \(condition)",
        valueNames.map { values[$0] ?? .null } + keyNames.map { keys[$0] ?? .null })
      if changes > 0 { return }
    } else if try !query("SELECT 1 FROM \(table.rawValue) WHERE \(condition)", keyNames.map { keys[$0] ?? .null })
      .isEmpty
    {
      return
    }
    try insert(table, keys.merging(values) { one, _ in one })
  }

  func insert(_ table: LibraryTable, _ values: [String: SQLValue]) throws {
    let names = values.keys.sorted()
    try execute(
      "INSERT INTO \(table.rawValue) (\(names.map { "\"\($0)\"" }.joined(separator: ", "))) VALUES ("
        + names.map { _ in "?" }.joined(separator: ", ") + ")",
      names.map { values[$0] ?? .null })
  }

  func removeFromService(_ origin: ContentOrigin) throws {
    try execute(
      "DELETE FROM service_item_rows WHERE module = ? AND content_id = ?", [.text(origin.module), .text(origin.id)])
  }
}
