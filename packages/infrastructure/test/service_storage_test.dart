import 'dart:io';

import 'package:core/core.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:infrastructure/infrastructure.dart';
import 'package:infrastructure/src/database/library_database.dart';
import 'package:test/test.dart';

const _song = Song(id: 'song', title: 'Canta', lyrics: 'Uno\n\nDos');
const _welcome = Announcement(id: 'w', title: 'Bienvenidos', text: 'Hola');
const _retreat = Announcement(id: 'r', title: 'Retiro', text: 'Pronto');
final _songItem = ServiceItem.inItsSection(_song.toProjectable());
final _welcomeItem = ServiceItem(
  section: ServiceSection.welcome,
  content: _welcome.toProjectable(),
);

const _firstVersionSql = '''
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
''';

const _secondVersionSql =
    '''
$_firstVersionSql;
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
''';

const _thirdVersionSql =
    '''
$_secondVersionSql;
ALTER TABLE service_item_rows ADD COLUMN "section" TEXT NULL
''';

class _OldVersion extends GeneratedDatabase {
  new(super.executor, this.schemaVersion, this._sql);

  final String _sql;

  @override
  final int schemaVersion;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      for (final statement in _sql.split(';')) {
        await customStatement(statement);
      }
    },
  );
}

void main() {
  late LibraryStorage storage;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    storage = LibraryStorage.inMemory();
    await storage.songs.save(_song);
    await storage.announcements.save(_welcome);
    await storage.announcements.save(_retreat);
    await storage.servicePlan.saveItems([_welcomeItem, _songItem]);
  });
  tearDown(() => storage.close());

  Future<List<String>> serviceTitles() async => [
    for (final item in (await storage.servicePlan.load()).items)
      item.content.title,
  ];

  Future<int> announcementCount() async =>
      (await storage.announcements.watchAll().first).length;

  test('keeps the order of the service and shows edited contents', () async {
    expect(await serviceTitles(), ['Bienvenidos', 'Canta']);

    await storage.servicePlan.saveItems([_songItem, _welcomeItem, _songItem]);
    await storage.songs.save(_song.copyWith(title: 'Nuevo'));

    expect(await serviceTitles(), ['Nuevo', 'Bienvenidos', 'Nuevo']);
  });

  test('finishing clears service and announcements, never songs', () async {
    await storage.servicePlan.finish();

    final plan = await storage.servicePlan.load();
    expect(plan.items, isEmpty);
    expect(plan.canRecover, isTrue);
    expect(await announcementCount(), 0);
    expect(await storage.songs.find('song'), _song);
  });

  test('recovers the finished service before the new items', () async {
    await storage.servicePlan.finish();
    await storage.servicePlan.saveItems([_songItem]);

    await storage.servicePlan.recover();

    expect(await serviceTitles(), ['Bienvenidos', 'Canta', 'Canta']);
    expect(await announcementCount(), 2);
    expect((await storage.servicePlan.load()).canRecover, isFalse);
  });

  test('finishing an empty service keeps the recoverable one', () async {
    await storage.servicePlan.finish();
    await storage.servicePlan.finish();
    await storage.servicePlan.recover();

    expect(await serviceTitles(), ['Bienvenidos', 'Canta']);
  });

  test('only the last finished service can be recovered', () async {
    await storage.servicePlan.finish();
    await storage.servicePlan.saveItems([_songItem]);
    await storage.servicePlan.finish();
    await storage.servicePlan.recover();

    expect(await serviceTitles(), ['Canta']);
    expect(await announcementCount(), 0);
  });

  test('deleting removes from the library, search and service', () async {
    await storage.songs.delete('song');
    await storage.announcements.delete('w');

    expect(await storage.songs.find('song'), isNull);
    expect(await storage.songs.search('canta').first, isEmpty);
    expect(await serviceTitles(), isEmpty);
    expect(await announcementCount(), 1);
  });

  test('nothing is recoverable once its contents were deleted', () async {
    await storage.announcements.delete('w');
    await storage.announcements.delete('r');
    await storage.servicePlan.finish();
    await storage.songs.delete('song');

    expect((await storage.servicePlan.load()).canRecover, isFalse);
  });

  test('CA-12 keeps the reference of the verses without their text', () async {
    const verse = ProjectableContent(
      origin: ContentOrigin(module: 'bible', id: '7/JHN.3.16-18'),
      title: 'Juan 3:16-18 · ABC',
      fragments: [],
    );
    await storage.servicePlan.saveItems([ServiceItem.inItsSection(verse)]);
    await storage.servicePlan.finish();
    await storage.servicePlan.recover();

    final plan = await storage.servicePlan.load();

    expect(plan.itemsIn(ServiceSection.verses).single.content, verse);
  });

  test('CA-11 keeps the settings apart from the session', () async {
    expect(await storage.settings.load(), const AppSettings());
    const settings = AppSettings(
      defaultVersionId: '7',
      theme: ProjectionTheme(tone: TextTone.cream),
    );
    await storage.settings.save(settings);
    await storage.servicePlan.finish();

    expect(await storage.settings.load(), settings);
    expect(await storage.session.load(), isNull);
  });

  for (final (criterion, id, data, matcher) in [
    (
      'CA-04 the last used version is not a choice',
      2,
      '{"versionId":"NTV"}',
      completion(const AppSettings()),
    ),
    ('CA-12 damaged settings are reported', 3, '[]', throwsFormatException),
  ]) {
    test(criterion, () async {
      final folder = await Directory.systemTemp.createTemp('settings');
      addTearDown(() => folder.delete(recursive: true));
      final path = '${folder.path}/library.sqlite';
      final database = LibraryDatabase(NativeDatabase(File(path)));
      await database
          .into(database.sessionRows)
          .insert(SessionRow(id: id, data: data));
      await database.close();
      final reopened = LibraryStorage.inFile(path);
      addTearDown(reopened.close);

      await expectLater(reopened.settings.load(), matcher);
    });
  }

  test('keeps the last session', () async {
    expect(await storage.session.load(), isNull);
    final content = _song.toProjectable();
    final session = Session(
      projection: ProjectionState(
        liveContent: content,
        liveFragment: content.fragments.last,
      ),
      background: 'sunset',
    );

    await storage.session.save(
      const Session(projection: ProjectionState(), background: 'night'),
    );
    await storage.session.save(session);

    expect(await storage.session.load(), session);
  });

  test('two welcomes are never left after recovering', () async {
    await storage.servicePlan.finish();
    const other = Announcement(id: 'o', title: 'Otra', text: 'Hola');
    await storage.announcements.save(other);
    await storage.servicePlan.saveItems([
      ServiceItem(
        section: ServiceSection.welcome,
        content: other.toProjectable(),
      ),
    ]);

    await storage.servicePlan.recover();

    final plan = await storage.servicePlan.load();
    expect(plan.itemsIn(ServiceSection.welcome), [_welcomeItem]);
    expect(plan.itemsIn(ServiceSection.announcements), hasLength(1));
  });

  for (final (version, sql, itemCount) in [
    (1, _firstVersionSql, 0),
    (2, _secondVersionSql, 2),
    (3, _thirdVersionSql, 2),
  ]) {
    test('a library from version $version keeps its data', () async {
      final folder = await Directory.systemTemp.createTemp('library');
      addTearDown(() => folder.delete(recursive: true));
      final file = File('${folder.path}/library.sqlite');
      final old = _OldVersion(NativeDatabase(file), version, sql);
      await old.customSelect('SELECT 1').get();
      await old.close();

      final updated = LibraryStorage.inFile(file.path);
      addTearDown(updated.close);

      expect(
        (await updated.songs.search('ana').first).single.song,
        _song.copyWith(artists: ['Ana']),
      );
      expect(await updated.announcements.watchAll().first, [_welcome]);
      expect((await updated.servicePlan.load()).items, hasLength(itemCount));

      await updated.servicePlan.saveItems([_welcomeItem]);
      expect((await updated.servicePlan.load()).items, [_welcomeItem]);
    });
  }
}
