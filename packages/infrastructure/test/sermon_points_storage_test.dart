import 'dart:io';

import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:test/test.dart';

const _seventhVersionSql = '''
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
  "preacher" TEXT NOT NULL, PRIMARY KEY ("is_finished"));
INSERT INTO sermon_rows VALUES (0, 'La fe', 'Ana Ruiz'), (1, 'Antes', 'Luis')
''';

const _points = [
  SermonPoint(
    id: 'a',
    text: 'Creer',
    marks: [TextMark(format: TextFormat.highlight, start: 0, end: 5)],
    subpoints: [StyledText('Hebreos 11')],
  ),
  SermonPoint(id: 'b', text: 'Esperar'),
];

class _OldVersion extends GeneratedDatabase {
  new(super.executor, this.schemaVersion);

  @override
  final int schemaVersion;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      for (final statement in _seventhVersionSql.split(';')) {
        await customStatement(statement);
      }
    },
  );
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  Future<File> newFile() async {
    final folder = await Directory.systemTemp.createTemp('points');
    addTearDown(() => folder.delete(recursive: true));
    return File('${folder.path}/library.sqlite');
  }

  test('046 CA-08 the points go with the service and come back', () async {
    final storage = LibraryStorage.inMemory();
    addTearDown(storage.close);
    final service = storage.servicePlan;
    await service.saveSermon(const Sermon(points: _points));
    expect((await service.load()).sermon.points, _points);

    await service.finish();
    final finished = await service.load();
    expect(finished.sermon.points, isEmpty);
    expect(finished.canRecover, isTrue);

    await service.recover();
    expect((await service.load()).sermon.points, _points);

    await service.saveSermon(const Sermon());
    expect((await service.load()).sermon, const Sermon());
  });

  test('046 CA-08 a library from version 7 keeps its sermon', () async {
    final file = await newFile();
    final old = _OldVersion(NativeDatabase(file), 7);
    await old.customSelect('SELECT 1').get();
    await old.close();

    final updated = LibraryStorage.inFile(file.path);
    const sermon = Sermon(topic: 'La fe', preacher: 'Ana Ruiz');
    expect((await updated.servicePlan.load()).sermon, sermon);
    await updated.servicePlan.saveSermon(sermon.copyWith(points: _points));
    await updated.close();

    final reopened = LibraryStorage.inFile(file.path);
    addTearDown(reopened.close);
    expect((await reopened.servicePlan.load()).sermon.points, _points);
    await reopened.servicePlan.recover();
    expect((await reopened.servicePlan.load()).sermon.topic, 'Antes');
  });

  test('046 CA-08 damaged points never stop the service', () async {
    final file = await newFile();
    final storage = LibraryStorage.inFile(file.path);
    await storage.servicePlan.saveSermon(
      const Sermon(topic: 'La fe', points: _points),
    );
    await storage.close();
    final raw = _OldVersion(NativeDatabase(file), 11);
    await raw.customStatement("UPDATE sermon_rows SET points = '[{'");
    await raw.close();

    final reopened = LibraryStorage.inFile(file.path);
    addTearDown(reopened.close);
    expect(
      (await reopened.servicePlan.load()).sermon,
      const Sermon(topic: 'La fe'),
    );
  });

  test('053 RF-8 the design and the title go with the service', () async {
    final storage = LibraryStorage.inMemory();
    addTearDown(storage.close);
    final service = storage.servicePlan;
    const sermon = Sermon(
      preacher: 'Ana',
      title: PreacherTitle.womanPastor,
      design: CardDesign.side,
      pointsMode: PointsMode.oneByOne,
    );
    await service.saveSermon(sermon);
    expect((await service.load()).sermon, sermon);
    await service.finish();
    expect((await service.load()).sermon, const Sermon());
    await service.recover();
    expect((await service.load()).sermon, sermon);
  });

  test('053 RF-8 only a design is kept, without a service to finish', () async {
    final storage = LibraryStorage.inMemory();
    addTearDown(storage.close);
    final service = storage.servicePlan;
    const sermon = Sermon(design: CardDesign.top);
    await service.saveSermon(sermon);
    await service.finish();
    final plan = await service.load();
    expect(plan.sermon, sermon);
    expect(plan.canRecover, isFalse);
  });

  test('053 RF-2 RF-3 a library from before keeps its sermon', () async {
    final file = await newFile();
    final old = _OldVersion(NativeDatabase(file), 8);
    await old.customStatement(
      'ALTER TABLE sermon_rows '
      """ADD COLUMN "points" TEXT NOT NULL DEFAULT '[]'""",
    );
    await old.customStatement(
      "UPDATE sermon_rows SET preacher = 'Hna. Yami', points = ? "
      'WHERE is_finished = 0',
      ['[{"id":"a","text":"Creer","detail":"Hebreos 11"}]'],
    );
    await old.close();

    final updated = LibraryStorage.inFile(file.path);
    addTearDown(updated.close);
    expect(
      (await updated.servicePlan.load()).sermon,
      const Sermon(
        topic: 'La fe',
        title: PreacherTitle.sister,
        preacher: 'Yami',
        points: [
          SermonPoint(
            id: 'a',
            text: 'Creer',
            subpoints: [StyledText('Hebreos 11')],
          ),
        ],
      ),
    );
    await updated.servicePlan.recover();
    expect((await updated.servicePlan.load()).sermon.fullPreacher, 'Luis');
  });
}
