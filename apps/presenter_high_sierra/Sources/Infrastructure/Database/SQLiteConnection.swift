import Foundation
import SQLite3

private let transientText = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

public final class SQLiteConnection {
  private let handle: OpaquePointer

  public init(path: String, readOnly: Bool = false) throws {
    var opened: OpaquePointer?
    let flags = readOnly ? SQLITE_OPEN_READONLY : (SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE)
    let status = sqlite3_open_v2(path, &opened, flags | SQLITE_OPEN_FULLMUTEX, nil)
    guard status == SQLITE_OK, let handle = opened else {
      if let failed = opened { sqlite3_close(failed) }
      throw SQLError("Cannot open \(path)")
    }
    self.handle = handle
    sqlite3_busy_timeout(handle, 5000)
  }

  deinit { sqlite3_close(handle) }

  public static var version: String { String(cString: sqlite3_libversion()) }

  var changes: Int { Int(sqlite3_changes(handle)) }

  func execute(_ sql: String, _ values: [SQLValue] = []) throws {
    let statement = try prepare(sql, values)
    defer { sqlite3_finalize(statement) }
    var status = sqlite3_step(statement)
    while status == SQLITE_ROW { status = sqlite3_step(statement) }
    guard status == SQLITE_DONE else { throw lastError(sql) }
  }

  func executeScript(_ sql: String) throws {
    guard sqlite3_exec(handle, sql, nil, nil, nil) == SQLITE_OK else { throw lastError(sql) }
  }

  func query(_ sql: String, _ values: [SQLValue] = []) throws -> [SQLRow] {
    let statement = try prepare(sql, values)
    defer { sqlite3_finalize(statement) }
    var rows: [SQLRow] = []
    var status = sqlite3_step(statement)
    while status == SQLITE_ROW {
      rows.append(readRow(statement))
      status = sqlite3_step(statement)
    }
    guard status == SQLITE_DONE else { throw lastError(sql) }
    return rows
  }

  func transaction<Value>(_ work: () throws -> Value) throws -> Value {
    try execute("BEGIN IMMEDIATE")
    do {
      let value = try work()
      try execute("COMMIT")
      return value
    } catch {
      try? execute("ROLLBACK")
      throw error
    }
  }

  func backup(into target: SQLiteConnection) throws {
    guard let backup = sqlite3_backup_init(target.handle, "main", handle, "main") else {
      throw target.lastError("backup")
    }
    let status = sqlite3_backup_step(backup, -1)
    sqlite3_backup_finish(backup)
    guard status == SQLITE_DONE else { throw target.lastError("backup") }
  }

  private func prepare(_ sql: String, _ values: [SQLValue]) throws -> OpaquePointer {
    var prepared: OpaquePointer?
    guard sqlite3_prepare_v2(handle, sql, -1, &prepared, nil) == SQLITE_OK, let statement = prepared else {
      throw lastError(sql)
    }
    for (index, value) in values.enumerated() {
      let position = Int32(index + 1)
      switch value {
      case .null: sqlite3_bind_null(statement, position)
      case .int(let number): sqlite3_bind_int64(statement, position, number)
      case .double(let number): sqlite3_bind_double(statement, position, number)
      case .text(let text): sqlite3_bind_text(statement, position, text, -1, transientText)
      }
    }
    return statement
  }

  private func readRow(_ statement: OpaquePointer) -> SQLRow {
    var values: [String: SQLValue] = [:]
    for column in 0..<sqlite3_column_count(statement) {
      let name = String(cString: sqlite3_column_name(statement, column))
      switch sqlite3_column_type(statement, column) {
      case SQLITE_INTEGER: values[name] = .int(sqlite3_column_int64(statement, column))
      case SQLITE_FLOAT: values[name] = .double(sqlite3_column_double(statement, column))
      case SQLITE_TEXT:
        values[name] = sqlite3_column_text(statement, column).map { .text(String(cString: $0)) } ?? .null
      default: values[name] = .null
      }
    }
    return SQLRow(values)
  }

  private func lastError(_ sql: String) -> SQLError {
    SQLError("\(String(cString: sqlite3_errmsg(handle))) in \(sql)")
  }
}
