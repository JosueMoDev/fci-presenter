import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:infrastructure/src/database/library_database.dart';

class DriftAnnouncementRepository implements AnnouncementRepository {
  const new(this._database);

  final LibraryDatabase _database;

  @override
  Stream<List<Announcement>> watchAll() =>
      (_database.select(
        _database.announcementRows,
      )..where((table) => table.isFinished.equals(false))).watch().map(
        (rows) => rows.map(_fromRow).toList()
          ..sort(
            (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
          ),
      );

  @override
  Future<Announcement?> find(String id) async {
    final row = await (_database.select(
      _database.announcementRows,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  @override
  Future<void> save(Announcement announcement) => _database
      .into(_database.announcementRows)
      .insertOnConflictUpdate(
        AnnouncementRowsCompanion.insert(
          id: announcement.id,
          title: announcement.title,
          body: announcement.text,
          expiresOn: Value(
            announcement.expiresOn?.toIso8601String().split('T').first,
          ),
          kind: Value(announcement.kind),
        ),
      );

  @override
  Future<void> delete(String id) => _database.transaction(() async {
    await (_database.delete(
      _database.announcementRows,
    )..where((table) => table.id.equals(id))).go();
    await _database.removeFromService(
      ContentOrigin(module: Announcement.module, id: id),
    );
  });

  Announcement _fromRow(AnnouncementRow row) {
    final expiresOn = row.expiresOn;
    return Announcement(
      id: row.id,
      title: row.title,
      text: row.body,
      expiresOn: expiresOn == null ? null : DateTime.tryParse(expiresOn),
      kind: row.kind,
    );
  }
}
