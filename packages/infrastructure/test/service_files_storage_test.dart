import 'dart:io';

import 'package:core/core.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:test/test.dart';

const _report = ProjectableContent(
  origin: ContentOrigin(module: ServiceFile.module, id: 'report'),
  title: 'Informe.pdf',
  fragments: [
    Fragment(
      id: 'page-1',
      text: 'Página 1',
      picture: Picture(file: 'servicio-1.pdf', page: 1),
    ),
    Fragment(
      id: 'page-2',
      text: 'Página 2',
      picture: Picture(file: 'servicio-1.pdf', page: 2),
    ),
  ],
);
const _photo = ProjectableContent(
  origin: ContentOrigin(module: ServiceFile.module, id: 'photo'),
  title: 'foto.jpg',
  fragments: [
    Fragment(
      id: 'servicio-2.jpg',
      text: 'foto.jpg',
      picture: Picture(file: 'servicio-2.jpg'),
    ),
  ],
);

const _fifthVersionSql = '''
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
  (position, module, content_id, section, title, is_finished) VALUES
  (0, 'bible', '7/JHN.3.16', 'verses', 'Juan 3:16 · ABC', 0)
''';

class _FifthVersion extends GeneratedDatabase {
  new(super.executor);

  @override
  int get schemaVersion => 5;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      for (final statement in _fifthVersionSql.split(';')) {
        await customStatement(statement);
      }
    },
  );
}

void main() {
  late LibraryStorage storage;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() => storage = LibraryStorage.inMemory());
  tearDown(() => storage.close());

  Future<List<ProjectableContent>> stored() async => [
    for (final item in (await storage.servicePlan.load()).items) item.content,
  ];

  test('033 CA-02 los archivos siguen en su orden al reabrir', () async {
    await storage.servicePlan.saveItems([
      ServiceItem.inItsSection(_photo),
      ServiceItem.inItsSection(_report),
    ]);
    final plan = await storage.servicePlan.load();
    expect(await stored(), [_photo, _report]);
    expect(plan.itemsIn(ServiceSection.files), hasLength(2));
  });

  test('033 un servicio terminado conserva sus archivos', () async {
    await storage.servicePlan.saveItems([ServiceItem.inItsSection(_report)]);
    expect(await storage.servicePlan.finishedItems(), isEmpty);
    await storage.servicePlan.finish();
    final finished = await storage.servicePlan.finishedItems();
    expect(finished.single.content, _report);
    expect(await stored(), isEmpty);
    await storage.servicePlan.recover();
    expect(await stored(), [_report]);
  });

  test('033 CA-02 una base anterior conserva el servicio', () async {
    final folder = await Directory.systemTemp.createTemp('files');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/library.sqlite');
    final old = _FifthVersion(NativeDatabase(file));
    await old.customSelect('SELECT 1').get();
    await old.close();

    await storage.close();
    storage = LibraryStorage.inFile(file.path);
    final plan = await storage.servicePlan.load();
    expect(plan.items.single.content.title, 'Juan 3:16 · ABC');
    await storage.servicePlan.saveItems([
      ...plan.items,
      ServiceItem.inItsSection(_photo),
    ]);
    expect((await stored()).last, _photo);
  });
}
