import 'dart:io';

import 'package:core/core.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:test/test.dart';

const _song = Song(id: 'song', title: 'Canta', lyrics: 'Uno\n\nDos');
const _birthday = Announcement(id: 'b', title: 'Ana', text: 'Felicidades');
const _sermon = Sermon(topic: 'La fe', preacher: 'Ana Ruiz');
const _reading = ProjectableContent(
  origin: ContentOrigin(module: 'bible', id: '7/PSA.100.1-5'),
  title: 'Salmos 100:1-5 · ABC',
  fragments: [],
);

const _fourthVersionSql = '''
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
''';

class _FourthVersion extends GeneratedDatabase {
  new(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      for (final statement in _fourthVersionSql.split(';')) {
        await customStatement(statement);
      }
    },
  );
}

class _CurrentVersion extends GeneratedDatabase {
  new(super.executor);

  @override
  int get schemaVersion => 10;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];
}

void main() {
  late LibraryStorage storage;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    storage = LibraryStorage.inMemory();
    await storage.songs.save(_song);
    await storage.announcements.save(_birthday);
    await storage.servicePlan.saveWelcome('Hola a todos');
    await storage.servicePlan.saveSermon(_sermon);
    await storage.servicePlan.saveItems(
      const ServicePlan()
          .withReading(_reading)
          .add(_song.toProjectable())
          .add(_birthday.toProjectable())
          .items,
    );
  });
  tearDown(() => storage.close());

  test('CA-06 a new library already has the welcome', () async {
    final empty = LibraryStorage.inMemory();
    addTearDown(empty.close);

    expect(await empty.servicePlan.load(), const ServicePlan());
  });

  test('CA-03 the whole itinerary comes back', () async {
    final plan = await storage.servicePlan.load();

    expect(plan.welcome, 'Hola a todos');
    expect(plan.sermon, _sermon);
    expect(plan.itemsIn(ServiceSection.reading).single.content, _reading);
    expect(plan.items, hasLength(3));
  });

  test('CA-05 finishing keeps the welcome and clears the rest', () async {
    await storage.servicePlan.finish();

    expect(
      await storage.servicePlan.load(),
      const ServicePlan(welcome: 'Hola a todos', canRecover: true),
    );
    expect(await storage.announcements.watchAll().first, isEmpty);
  });

  test('CA-05 recovering brings back the reading and the sermon', () async {
    final before = await storage.servicePlan.load();
    await storage.servicePlan.finish();
    await storage.servicePlan.saveWelcome('Otra bienvenida');

    await storage.servicePlan.recover();

    expect(
      await storage.servicePlan.load(),
      before.copyWith(welcome: 'Otra bienvenida'),
    );
    expect(await storage.announcements.watchAll().first, [_birthday]);
  });

  test('CA-05 recovering never leaves two readings', () async {
    await storage.servicePlan.finish();
    final other = _reading.copyWith(
      origin: const ContentOrigin(module: 'bible', id: '7/PSA.23.1'),
    );
    await storage.servicePlan.saveItems(
      const ServicePlan().withReading(other).items,
    );

    await storage.servicePlan.recover();

    final plan = await storage.servicePlan.load();
    expect(plan.itemsIn(ServiceSection.reading).single.content, _reading);
  });

  test('CA-05 a service with only the sermon can be recovered', () async {
    final only = LibraryStorage.inMemory();
    addTearDown(only.close);
    await only.servicePlan.saveSermon(_sermon);

    await only.servicePlan.finish();
    expect((await only.servicePlan.load()).canRecover, isTrue);
    await only.servicePlan.recover();

    expect((await only.servicePlan.load()).sermon, _sermon);
  });

  test('041 CA-07 the old kinds are kept as plain announcements', () async {
    final folder = await Directory.systemTemp.createTemp('library');
    addTearDown(() => folder.delete(recursive: true));
    final path = '${folder.path}/library.sqlite';
    final before = LibraryStorage.inFile(path);
    await before.announcements.save(_birthday);
    await before.servicePlan.saveItems(
      const ServicePlan().add(_birthday.toProjectable()).items,
    );
    await before.close();
    final raw = _CurrentVersion(NativeDatabase(File(path)));
    await raw.customStatement(
      "UPDATE announcement_rows SET kind = 'birthday', "
      "expires_on = '2020-01-01'",
    );
    await raw.close();

    final updated = LibraryStorage.inFile(path);
    addTearDown(updated.close);

    expect(await updated.announcements.find('b'), _birthday);
    final plan = await updated.servicePlan.load();
    expect(plan.items.single.content, _birthday.toProjectable());
  });

  test('CA-12 songs are found with or without accents', () async {
    await storage.songs.save(
      const Song(
        id: 'faith',
        title: 'Tu fidelidad',
        lyrics: 'Cada día veo tu amor',
        artists: ['José Peña'],
      ),
    );

    for (final query in ['FIDELIDAD', 'jose pena', 'josé', 'cada dia veo']) {
      final matches = await storage.songs.search(query).first;
      expect(matches.single.song.id, 'faith', reason: query);
    }
  });

  test('CA-26 a library from version 4 keeps its data', () async {
    final folder = await Directory.systemTemp.createTemp('library');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/library.sqlite');
    final old = _FourthVersion(NativeDatabase(file));
    await old.customSelect('SELECT 1').get();
    await old.close();

    final updated = LibraryStorage.inFile(file.path);
    addTearDown(updated.close);
    final plan = await updated.servicePlan.load();

    expect(plan.welcome, 'Pasen adelante');
    expect(plan.canRecover, isTrue);
    expect(
      [for (final item in plan.items) (item.section, item.content.title)],
      [
        (ServiceSection.music, 'Canta'),
        (ServiceSection.verses, 'Juan 3:16 · ABC'),
        (ServiceSection.announcements, 'Retiro'),
      ],
    );
    expect(await updated.announcements.watchAll().first, const [
      Announcement(id: 'r', title: 'Retiro', text: 'Pronto'),
    ]);

    await updated.servicePlan.recover();
    final recovered = await updated.servicePlan.load();
    expect(recovered.welcome, 'Pasen adelante');
    expect(
      recovered
          .itemsIn(ServiceSection.announcements)
          .map((item) => item.content.title),
      ['Antes', 'Retiro'],
    );
  });
}
