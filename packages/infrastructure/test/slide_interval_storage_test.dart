import 'dart:io';

import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:test/test.dart';

const _sixthVersionSql = '''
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
  PRIMARY KEY ("id"));
CREATE TABLE "service_item_rows" (
  "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
  "position" INTEGER NOT NULL, "module" TEXT NOT NULL,
  "content_id" TEXT NOT NULL, "section" TEXT NULL, "title" TEXT NULL,
  "fragments" TEXT NULL,
  "is_finished" INTEGER NOT NULL DEFAULT 0);
CREATE TABLE "session_rows" (
  "id" INTEGER NOT NULL, "data" TEXT NOT NULL, PRIMARY KEY ("id"));
CREATE VIRTUAL TABLE song_search USING fts5(
  song_id UNINDEXED, title, artists, labels, lyrics,
  tokenize = 'unicode61 remove_diacritics 2');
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
''';

final ProjectableContent _group = ServiceFile.images(
  id: 'g',
  images: [
    (name: 'a.jpg', file: 'servicio-a.jpg'),
    (name: 'b.jpg', file: 'servicio-b.jpg'),
  ],
);

class _SixthVersion extends GeneratedDatabase {
  new(super.executor);

  @override
  int get schemaVersion => 6;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      for (final statement in _sixthVersionSql.split(';')) {
        await customStatement(statement);
      }
    },
  );
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('036 CA-02 el tiempo del grupo se conserva', () async {
    final storage = LibraryStorage.inMemory();
    addTearDown(storage.close);
    final slow = _group.copyWith(interval: SlideInterval.ten);
    await storage.servicePlan.saveItems([ServiceItem.inItsSection(slow)]);
    expect((await storage.servicePlan.load()).items.single.content, slow);
    await storage.servicePlan.finish();
    await storage.servicePlan.recover();
    expect((await storage.servicePlan.load()).items.single.content, slow);
  });

  test('036 CA-02 una base anterior conserva sus archivos', () async {
    final folder = await Directory.systemTemp.createTemp('interval');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/library.sqlite');
    final old = _SixthVersion(NativeDatabase(file));
    await old.customSelect('SELECT 1').get();
    await old.close();
    final storage = LibraryStorage.inFile(file.path);
    addTearDown(storage.close);
    expect((await storage.servicePlan.load()).items.single.content, _group);
  });
}
