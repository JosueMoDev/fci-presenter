enum OldSchemas {
  static let first = """
    CREATE TABLE "song_rows" (
      "id" TEXT NOT NULL, "title" TEXT NOT NULL, "lyrics" TEXT NOT NULL,
      PRIMARY KEY ("id"));
    CREATE TABLE "song_label_rows" (
      "song_id" TEXT NOT NULL REFERENCES song_rows (id) ON DELETE CASCADE,
      "kind" TEXT NOT NULL, "position" INTEGER NOT NULL, "name" TEXT NOT NULL,
      PRIMARY KEY ("song_id", "kind", "position"));
    CREATE TABLE "announcement_rows" (
      "id" TEXT NOT NULL, "title" TEXT NOT NULL, "body" TEXT NOT NULL,
      "expires_on" TEXT NULL, PRIMARY KEY ("id"));
    CREATE VIRTUAL TABLE song_search USING fts5(
      song_id UNINDEXED, title, artists, labels, lyrics,
      tokenize = 'unicode61 remove_diacritics 2');
    INSERT INTO song_rows VALUES ('song', 'Canta', 'Uno\n\nDos');
    INSERT INTO song_label_rows VALUES ('song', 'artist', 0, 'Ana');
    INSERT INTO song_search VALUES ('song', 'Canta', 'Ana', '', 'Uno Dos');
    INSERT INTO announcement_rows VALUES ('w', 'Bienvenidos', 'Hola', NULL)
    """

  static let second = """
    \(first);
    ALTER TABLE announcement_rows
      ADD COLUMN "is_finished" INTEGER NOT NULL DEFAULT 0;
    CREATE TABLE "service_item_rows" (
      "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      "position" INTEGER NOT NULL, "module" TEXT NOT NULL,
      "content_id" TEXT NOT NULL, "is_finished" INTEGER NOT NULL DEFAULT 0);
    CREATE TABLE "session_rows" (
      "id" INTEGER NOT NULL, "data" TEXT NOT NULL, PRIMARY KEY ("id"));
    INSERT INTO service_item_rows (position, module, content_id)
      VALUES (0, 'announcements', 'w'), (1, 'songs', 'song')
    """

  static let third = """
    \(second);
    ALTER TABLE service_item_rows ADD COLUMN "section" TEXT NULL
    """

  private static let songTables = """
    CREATE TABLE "song_rows" (
      "id" TEXT NOT NULL, "title" TEXT NOT NULL, "lyrics" TEXT NOT NULL,
      PRIMARY KEY ("id"));
    CREATE TABLE "song_label_rows" (
      "song_id" TEXT NOT NULL REFERENCES song_rows (id) ON DELETE CASCADE,
      "kind" TEXT NOT NULL, "position" INTEGER NOT NULL, "name" TEXT NOT NULL,
      PRIMARY KEY ("song_id", "kind", "position"));
    CREATE TABLE "announcement_rows" (
      "id" TEXT NOT NULL, "title" TEXT NOT NULL, "body" TEXT NOT NULL,
      "expires_on" TEXT NULL, "is_finished" INTEGER NOT NULL DEFAULT 0,
      "kind" TEXT NOT NULL DEFAULT 'notice',
      PRIMARY KEY ("id"))
    """

  private static let sessionAndSearch = """
    CREATE TABLE "session_rows" (
      "id" INTEGER NOT NULL, "data" TEXT NOT NULL, PRIMARY KEY ("id"));
    CREATE VIRTUAL TABLE song_search USING fts5(
      song_id UNINDEXED, title, artists, labels, lyrics,
      tokenize = 'unicode61 remove_diacritics 2')
    """

  static let fifth = """
    \(songTables);
    CREATE TABLE "service_item_rows" (
      "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      "position" INTEGER NOT NULL, "module" TEXT NOT NULL,
      "content_id" TEXT NOT NULL, "section" TEXT NULL, "title" TEXT NULL,
      "is_finished" INTEGER NOT NULL DEFAULT 0);
    \(sessionAndSearch);
    CREATE TABLE "sermon_rows" (
      "is_finished" INTEGER NOT NULL, "topic" TEXT NOT NULL,
      "preacher" TEXT NOT NULL, PRIMARY KEY ("is_finished"));
    INSERT INTO service_item_rows
      (position, module, content_id, section, title, is_finished) VALUES
      (0, 'bible', '7/JHN.3.16', 'verses', 'Juan 3:16 · ABC', 0)
    """

  static let sixth = """
    \(songTables);
    CREATE TABLE "service_item_rows" (
      "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      "position" INTEGER NOT NULL, "module" TEXT NOT NULL,
      "content_id" TEXT NOT NULL, "section" TEXT NULL, "title" TEXT NULL,
      "fragments" TEXT NULL,
      "is_finished" INTEGER NOT NULL DEFAULT 0);
    \(sessionAndSearch);
    CREATE TABLE "sermon_rows" (
      "is_finished" INTEGER NOT NULL, "topic" TEXT NOT NULL,
      "preacher" TEXT NOT NULL, PRIMARY KEY ("is_finished"));
    INSERT INTO service_item_rows
      (position, module, content_id, section, title, fragments) VALUES
      (0, 'files', 'g', 'files', 'a.jpg y 1 más',
      '[{"id":"servicio-a.jpg","text":"a.jpg","citation":null,
         "attribution":null,"layout":"full",
         "picture":{"file":"servicio-a.jpg","page":null}},
        {"id":"servicio-b.jpg","text":"b.jpg","citation":null,
         "attribution":null,"layout":"full",
         "picture":{"file":"servicio-b.jpg","page":null}}]')
    """

  private static let itemsWithInterval = """
    CREATE TABLE "service_item_rows" (
      "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      "position" INTEGER NOT NULL, "module" TEXT NOT NULL,
      "content_id" TEXT NOT NULL, "section" TEXT NULL, "title" TEXT NULL,
      "fragments" TEXT NULL, "interval" INTEGER NULL,
      "is_finished" INTEGER NOT NULL DEFAULT 0)
    """

  static let seventh = """
    \(songTables);
    \(itemsWithInterval);
    \(sessionAndSearch);
    CREATE TABLE "sermon_rows" (
      "is_finished" INTEGER NOT NULL, "topic" TEXT NOT NULL,
      "preacher" TEXT NOT NULL, PRIMARY KEY ("is_finished"));
    INSERT INTO sermon_rows VALUES (0, 'La fe', 'Ana Ruiz'), (1, 'Antes', 'Luis')
    """

  private static let sermonWithPoints = """
    CREATE TABLE "sermon_rows" (
      "is_finished" INTEGER NOT NULL, "topic" TEXT NOT NULL,
      "preacher" TEXT NOT NULL,
      "points" TEXT NOT NULL DEFAULT '[]', PRIMARY KEY ("is_finished"))
    """

  static let eighth = """
    \(songTables);
    \(itemsWithInterval);
    \(sessionAndSearch);
    \(sermonWithPoints);
    INSERT INTO sermon_rows VALUES (0, 'La fe', 'Ana Ruiz', '[]')
    """

  static let ninth = """
    \(songTables);
    \(itemsWithInterval);
    \(sessionAndSearch);
    \(sermonWithPoints);
    CREATE TABLE "visitors_rows" (
      "is_finished" INTEGER NOT NULL, "names" TEXT NOT NULL,
      PRIMARY KEY ("is_finished"));
    INSERT INTO song_rows VALUES ('a', 'Gracias', 'Uno')
    """

  static let fourth = """
    CREATE TABLE "song_rows" (
      "id" TEXT NOT NULL, "title" TEXT NOT NULL, "lyrics" TEXT NOT NULL,
      PRIMARY KEY ("id"));
    CREATE TABLE "song_label_rows" (
      "song_id" TEXT NOT NULL REFERENCES song_rows (id) ON DELETE CASCADE,
      "kind" TEXT NOT NULL, "position" INTEGER NOT NULL, "name" TEXT NOT NULL,
      PRIMARY KEY ("song_id", "kind", "position"));
    CREATE TABLE "announcement_rows" (
      "id" TEXT NOT NULL, "title" TEXT NOT NULL, "body" TEXT NOT NULL,
      "expires_on" TEXT NULL, "is_finished" INTEGER NOT NULL DEFAULT 0,
      PRIMARY KEY ("id"));
    CREATE TABLE "service_item_rows" (
      "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      "position" INTEGER NOT NULL, "module" TEXT NOT NULL,
      "content_id" TEXT NOT NULL, "section" TEXT NULL, "title" TEXT NULL,
      "is_finished" INTEGER NOT NULL DEFAULT 0);
    CREATE TABLE "session_rows" (
      "id" INTEGER NOT NULL, "data" TEXT NOT NULL, PRIMARY KEY ("id"));
    CREATE VIRTUAL TABLE song_search USING fts5(
      song_id UNINDEXED, title, artists, labels, lyrics,
      tokenize = 'unicode61 remove_diacritics 2');
    INSERT INTO song_rows VALUES ('song', 'Canta', 'Uno');
    INSERT INTO song_search VALUES ('song', 'Canta', '', '', 'Uno');
    INSERT INTO announcement_rows VALUES
      ('w', 'Saludo', 'Pasen adelante', NULL, 0),
      ('r', 'Retiro', 'Pronto', NULL, 0),
      ('old', 'Antes', 'Saludo anterior', NULL, 1);
    INSERT INTO service_item_rows
      (position, module, content_id, section, title, is_finished) VALUES
      (0, 'announcements', 'w', 'welcome', NULL, 0),
      (1, 'songs', 'song', 'music', NULL, 0),
      (2, 'bible', '7/JHN.3.16', 'verses', 'Juan 3:16 · ABC', 0),
      (3, 'announcements', 'r', 'announcements', NULL, 0),
      (0, 'announcements', 'old', 'welcome', NULL, 1)
    """
}
