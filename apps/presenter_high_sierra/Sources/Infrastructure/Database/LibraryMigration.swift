import Core

enum LibraryMigration {
  static func prepare(_ connection: SQLiteConnection) throws {
    let current = try connection.query("PRAGMA user_version").first?["user_version"].int ?? 0
    if current > LibrarySchema.version { throw SQLError("Library is newer than this app") }
    if current == LibrarySchema.version {
      try connection.execute("PRAGMA foreign_keys = ON")
      return
    }
    try connection.transaction {
      if current == 0 {
        try LibrarySchema.create(connection)
      } else {
        try upgrade(connection, from: current)
      }
      try connection.execute("PRAGMA user_version = \(LibrarySchema.version)")
    }
    try connection.execute("PRAGMA foreign_keys = ON")
  }

  private static func upgrade(_ connection: SQLiteConnection, from: Int) throws {
    let add = { (table: String, column: String) in
      try connection.execute("ALTER TABLE \(table) ADD COLUMN \(column);")
    }
    if from < 2 {
      try add("announcement_rows", LibrarySchema.finished)
      try connection.execute(LibrarySchema.serviceItems)
      try connection.execute(LibrarySchema.session)
    }
    if from == 2 { try add("service_item_rows", #""section" TEXT NULL"#) }
    if from == 2 || from == 3 { try add("service_item_rows", #""title" TEXT NULL"#) }
    if from >= 2 && from < 6 { try add("service_item_rows", #""fragments" TEXT NULL"#) }
    if from >= 2 && from < 7 { try add("service_item_rows", #""interval" INTEGER NULL"#) }
    if from >= 5 && from < 8 { try add("sermon_rows", #""points" TEXT NOT NULL DEFAULT '[]'"#) }
    if from >= 5 && from < 11 { try giveTitles(connection) }
    if from < 9 { try connection.execute(LibrarySchema.visitors) }
    if from < 10 { try connection.execute(LibrarySchema.songBackgrounds) }
    if from < 5 {
      try add("announcement_rows", #""kind" TEXT NOT NULL DEFAULT 'notice'"#)
      try connection.execute(LibrarySchema.sermons)
      try fixWelcome(connection)
    }
  }

  private static func giveTitles(_ connection: SQLiteConnection) throws {
    try connection.execute(#"ALTER TABLE sermon_rows ADD COLUMN "title" TEXT NULL;"#)
    try connection.execute(#"ALTER TABLE sermon_rows ADD COLUMN "design" TEXT NOT NULL DEFAULT 'classic';"#)
    try connection.execute(#"ALTER TABLE sermon_rows ADD COLUMN "points_mode" TEXT NOT NULL DEFAULT 'adding';"#)
    for row in try connection.query("SELECT is_finished, preacher FROM sermon_rows") {
      let separated = PreacherTitle.separate(row.text("preacher"))
      guard let title = separated.title else { continue }
      try connection.execute(
        "UPDATE sermon_rows SET title = ?, preacher = ? WHERE is_finished = ?",
        [.text(title.rawValue), .text(separated.name), row["is_finished"]])
    }
  }

  private static func fixWelcome(_ connection: SQLiteConnection) throws {
    let marked = "SELECT content_id FROM service_item_rows WHERE section = 'welcome' AND is_finished = 0"
    try connection.execute(
      "INSERT INTO session_rows (id, data) SELECT \(LibrarySchema.welcomeRowId), body FROM announcement_rows "
        + "WHERE id IN (\(marked)) LIMIT 1")
    try connection.execute("DELETE FROM announcement_rows WHERE id IN (\(marked))")
    try connection.execute(
      "DELETE FROM service_item_rows WHERE is_finished = 0 AND module = 'announcements' AND content_id IN (\(marked))")
    try connection.execute("UPDATE service_item_rows SET section = 'announcements' WHERE section = 'welcome'")
  }
}
