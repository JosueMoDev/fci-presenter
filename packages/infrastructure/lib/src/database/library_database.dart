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

@DataClassName('AnnouncementRow')
class AnnouncementRows extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get expiresOn => text().nullable()();
  BoolColumn get isFinished => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ServiceItemRow')
class ServiceItemRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get position => integer()();
  TextColumn get module => text()();
  TextColumn get contentId => text()();
  TextColumn get section => textEnum<ServiceSection>().nullable()();
  TextColumn get title => text().nullable()();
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
    ServiceItemRows,
    SessionRows,
  ],
)
class LibraryDatabase extends _$LibraryDatabase {
  new(super.e);

  @override
  int get schemaVersion => 4;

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
        return;
      }
      if (from < 3) {
        await migrator.addColumn(serviceItemRows, serviceItemRows.section);
      }
      if (from < 4) {
        await migrator.addColumn(serviceItemRows, serviceItemRows.title);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  Future<void> removeFromService(ContentOrigin origin) =>
      (delete(serviceItemRows)..where(
            (table) =>
                table.module.equals(origin.module) &
                table.contentId.equals(origin.id),
          ))
          .go();
}
