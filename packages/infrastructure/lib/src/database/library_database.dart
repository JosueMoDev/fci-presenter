import 'package:core/core.dart';
import 'package:drift/drift.dart';

part 'library_database.g.dart';

enum SongLabelKind { artist, genre, topic }

@DataClassName('SongRow')
class SongRows extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get lyrics => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SongLabelRow')
class SongLabelRows extends Table {
  TextColumn get songId =>
      text().references(SongRows, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<SongLabelKind>()();
  IntColumn get position => integer()();
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {songId, kind, position};
}

@DataClassName('SongBackgroundRow')
class SongBackgroundRows extends Table {
  TextColumn get songId =>
      text().references(SongRows, #id, onDelete: KeyAction.cascade)();
  TextColumn get background => text()();

  @override
  Set<Column<Object>> get primaryKey => {songId};
}

@DataClassName('AnnouncementRow')
class AnnouncementRows extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get expiresOn => text().nullable()();
  BoolColumn get isFinished => boolean().withDefault(const Constant(false))();
  TextColumn get kind => text().withDefault(const Constant('notice'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SermonRow')
class SermonRows extends Table {
  BoolColumn get isFinished => boolean()();
  TextColumn get topic => text()();
  TextColumn get preacher => text()();
  TextColumn get points => text().withDefault(const Constant('[]'))();
  TextColumn get title => text().nullable()();
  TextColumn get design => text().withDefault(const Constant('classic'))();
  TextColumn get pointsMode => text().withDefault(const Constant('adding'))();

  @override
  Set<Column<Object>> get primaryKey => {isFinished};
}

@DataClassName('VisitorsRow')
class VisitorsRows extends Table {
  BoolColumn get isFinished => boolean()();
  TextColumn get names => text()();

  @override
  Set<Column<Object>> get primaryKey => {isFinished};
}

@DataClassName('ServiceItemRow')
class ServiceItemRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get position => integer()();
  TextColumn get module => text()();
  TextColumn get contentId => text()();
  TextColumn get section => textEnum<ServiceSection>().nullable()();
  TextColumn get title => text().nullable()();
  TextColumn get fragments => text().nullable()();
  IntColumn get interval => integer().nullable()();
  BoolColumn get isFinished => boolean().withDefault(const Constant(false))();
}

@DataClassName('SessionRow')
class SessionRows extends Table {
  IntColumn get id => integer()();
  TextColumn get data => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    SongRows,
    SongLabelRows,
    AnnouncementRows,
    SermonRows,
    VisitorsRows,
    SongBackgroundRows,
    ServiceItemRows,
    SessionRows,
  ],
)
class LibraryDatabase extends _$LibraryDatabase {
  new(super.e);

  static const welcomeRowId = 4;
  static const visitorsMessageRowId = 5;
  static const visitorsPaceRowId = 6;

  @override
  int get schemaVersion => 11;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await customStatement(
        'CREATE VIRTUAL TABLE song_search USING fts5( '
        'song_id UNINDEXED, title, artists, labels, lyrics, '
        "tokenize = 'unicode61 remove_diacritics 2')",
      );
    },
    onUpgrade: (migrator, from, _) async {
      if (from < 2) {
        await migrator.addColumn(announcementRows, announcementRows.isFinished);
        await migrator.createTable(serviceItemRows);
        await migrator.createTable(sessionRows);
      }
      if (from == 2) {
        await migrator.addColumn(serviceItemRows, serviceItemRows.section);
      }
      if (from == 2 || from == 3) {
        await migrator.addColumn(serviceItemRows, serviceItemRows.title);
      }
      if (from >= 2 && from < 6) {
        await migrator.addColumn(serviceItemRows, serviceItemRows.fragments);
      }
      if (from >= 2 && from < 7) {
        await migrator.addColumn(serviceItemRows, serviceItemRows.interval);
      }
      if (from >= 5 && from < 8) {
        await migrator.addColumn(sermonRows, sermonRows.points);
      }
      if (from >= 5 && from < 11) await _giveTitles(migrator);
      if (from < 9) await migrator.createTable(visitorsRows);
      if (from < 10) await migrator.createTable(songBackgroundRows);
      if (from < 5) {
        await migrator.addColumn(announcementRows, announcementRows.kind);
        await migrator.createTable(sermonRows);
        await _fixWelcome();
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<void> _giveTitles(Migrator migrator) async {
    await migrator.addColumn(sermonRows, sermonRows.title);
    await migrator.addColumn(sermonRows, sermonRows.design);
    await migrator.addColumn(sermonRows, sermonRows.pointsMode);
    final written = await customSelect(
      'SELECT is_finished, preacher FROM sermon_rows',
    ).get();
    for (final row in written) {
      final (:title, :name) = PreacherTitle.separate(row.read('preacher'));
      if (title == null) continue;
      await customStatement(
        'UPDATE sermon_rows SET title = ?, preacher = ? WHERE is_finished = ?',
        [title.name, name, row.read<int>('is_finished')],
      );
    }
  }

  Future<void> _fixWelcome() async {
    const marked =
        'SELECT content_id FROM service_item_rows '
        "WHERE section = 'welcome' AND is_finished = 0";
    await customStatement(
      'INSERT INTO session_rows (id, data) '
      'SELECT $welcomeRowId, body FROM announcement_rows '
      'WHERE id IN ($marked) LIMIT 1',
    );
    await customStatement(
      'DELETE FROM announcement_rows WHERE id IN ($marked)',
    );
    await customStatement(
      'DELETE FROM service_item_rows WHERE is_finished = 0 '
      "AND module = 'announcements' AND content_id IN ($marked)",
    );
    await customStatement(
      "UPDATE service_item_rows SET section = 'announcements' "
      "WHERE section = 'welcome'",
    );
  }

  Future<void> removeFromService(ContentOrigin origin) =>
      (delete(serviceItemRows)..where(
            (table) =>
                table.module.equals(origin.module) &
                table.contentId.equals(origin.id),
          ))
          .go();
}
