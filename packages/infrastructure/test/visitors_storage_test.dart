import 'dart:io';

import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:test/test.dart';

const _eighthVersionSql = '''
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
  "fragments" TEXT NULL, "interval" INTEGER NULL,
  "is_finished" INTEGER NOT NULL DEFAULT 0);
CREATE TABLE "session_rows" (
  "id" INTEGER NOT NULL, "data" TEXT NOT NULL, PRIMARY KEY ("id"));
CREATE VIRTUAL TABLE song_search USING fts5(
  song_id UNINDEXED, title, artists, labels, lyrics,
  tokenize = 'unicode61 remove_diacritics 2');
CREATE TABLE "sermon_rows" (
  "is_finished" INTEGER NOT NULL, "topic" TEXT NOT NULL,
  "preacher" TEXT NOT NULL,
  "points" TEXT NOT NULL DEFAULT '[]', PRIMARY KEY ("is_finished"));
INSERT INTO sermon_rows VALUES (0, 'La fe', 'Ana Ruiz', '[]')
''';

class _EighthVersion extends GeneratedDatabase {
  new(super.executor);

  @override
  int get schemaVersion => 8;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      for (final statement in _eighthVersionSql.split(';')) {
        await customStatement(statement);
      }
    },
  );
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  const visitors = Visitors(message: '¡Qué alegría!', names: ['Ana', 'Luis']);

  test('047 CA-08 the names leave, come back, and the message stays', () async {
    final storage = LibraryStorage.inMemory();
    addTearDown(storage.close);
    final service = storage.servicePlan;
    Future<Visitors> stored() async => (await service.load()).visitors;
    expect(await stored(), const Visitors());

    await service.saveVisitors(visitors);
    expect(await stored(), visitors);
    await service.finish();
    expect(await stored(), visitors.copyWith(names: []));
    expect((await service.load()).canRecover, isTrue);

    await service.saveVisitors(visitors.copyWith(names: ['Luis', 'Eva']));
    await service.recover();
    expect((await stored()).names, ['Ana', 'Luis', 'Eva']);
    expect((await service.load()).canRecover, isFalse);
  });

  test('047 CA-12 the manual pace stays after finishing', () async {
    final storage = LibraryStorage.inMemory();
    addTearDown(storage.close);
    final service = storage.servicePlan;
    await service.saveVisitors(visitors.copyWith(passesAlone: false));
    await service.finish();
    expect((await service.load()).visitors.passesAlone, isFalse);
    await service.saveVisitors(visitors);
    expect((await service.load()).visitors.passesAlone, isTrue);
  });

  test('047 CA-08 the next finished service replaces the names', () async {
    final storage = LibraryStorage.inMemory();
    addTearDown(storage.close);
    final service = storage.servicePlan;
    await service.saveVisitors(visitors);
    await service.finish();
    await service.saveSermon(const Sermon(topic: 'La fe'));
    await service.finish();
    await service.recover();
    expect((await service.load()).visitors.names, isEmpty);
  });

  test('047 CA-08 a library from version 8 keeps its service', () async {
    final folder = await Directory.systemTemp.createTemp('visitors');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/library.sqlite');
    final old = _EighthVersion(NativeDatabase(file));
    await old.customSelect('SELECT 1').get();
    await old.close();

    final updated = LibraryStorage.inFile(file.path);
    addTearDown(updated.close);
    expect((await updated.servicePlan.load()).sermon.topic, 'La fe');
    await updated.servicePlan.saveVisitors(visitors);
    expect((await updated.servicePlan.load()).visitors, visitors);
  });
}
