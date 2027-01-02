enum LibrarySchema {
  static let version = 11

  static let welcomeRowId = 4
  static let visitorsMessageRowId = 5
  static let visitorsPaceRowId = 6

  static let finished = #""is_finished" INTEGER NOT NULL DEFAULT 0 CHECK ("is_finished" IN (0, 1))"#

  static let songs = """
    CREATE TABLE IF NOT EXISTS "song_rows" ("id" TEXT NOT NULL, "title" TEXT NOT NULL, \
    "lyrics" TEXT NOT NULL, PRIMARY KEY ("id"));
    """
  static let songLabels = """
    CREATE TABLE IF NOT EXISTS "song_label_rows" ("song_id" TEXT NOT NULL REFERENCES song_rows (id) \
    ON DELETE CASCADE, "kind" TEXT NOT NULL, "position" INTEGER NOT NULL, "name" TEXT NOT NULL, \
    PRIMARY KEY ("song_id", "kind", "position"));
    """
  static let songBackgrounds = """
    CREATE TABLE IF NOT EXISTS "song_background_rows" ("song_id" TEXT NOT NULL REFERENCES song_rows (id) \
    ON DELETE CASCADE, "background" TEXT NOT NULL, PRIMARY KEY ("song_id"));
    """
  static let announcements = """
    CREATE TABLE IF NOT EXISTS "announcement_rows" ("id" TEXT NOT NULL, "title" TEXT NOT NULL, \
    "body" TEXT NOT NULL, "expires_on" TEXT NULL, \(finished), \
    "kind" TEXT NOT NULL DEFAULT 'notice', PRIMARY KEY ("id"));
    """
  static let sermons = """
    CREATE TABLE IF NOT EXISTS "sermon_rows" ("is_finished" INTEGER NOT NULL CHECK ("is_finished" IN (0, 1)), \
    "topic" TEXT NOT NULL, "preacher" TEXT NOT NULL, "points" TEXT NOT NULL DEFAULT '[]', "title" TEXT NULL, \
    "design" TEXT NOT NULL DEFAULT 'classic', "points_mode" TEXT NOT NULL DEFAULT 'adding', \
    PRIMARY KEY ("is_finished"));
    """
  static let visitors = """
    CREATE TABLE IF NOT EXISTS "visitors_rows" ("is_finished" INTEGER NOT NULL CHECK ("is_finished" IN (0, 1)), \
    "names" TEXT NOT NULL, PRIMARY KEY ("is_finished"));
    """
  static let serviceItems = """
    CREATE TABLE IF NOT EXISTS "service_item_rows" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, \
    "position" INTEGER NOT NULL, "module" TEXT NOT NULL, "content_id" TEXT NOT NULL, "section" TEXT NULL, \
    "title" TEXT NULL, "fragments" TEXT NULL, "interval" INTEGER NULL, \(finished));
    """
  static let session = """
    CREATE TABLE IF NOT EXISTS "session_rows" ("id" INTEGER NOT NULL, "data" TEXT NOT NULL, PRIMARY KEY ("id"));
    """

  static func create(_ connection: SQLiteConnection) throws {
    for table in [songs, songLabels, announcements, sermons, visitors, songBackgrounds, serviceItems, session] {
      try connection.execute(table)
    }
  }
}
