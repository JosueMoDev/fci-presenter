import 'dart:convert';

import 'package:core/core.dart';
import 'package:infrastructure/src/database/library_database.dart';

class DriftSessionStore implements SessionStore {
  const new(this._database);

  static const _rowId = 1;

  final LibraryDatabase _database;

  @override
  Future<Session?> load() async {
    final row = await (_database.select(
      _database.sessionRows,
    )..where((table) => table.id.equals(_rowId))).getSingleOrNull();
    if (row == null) return null;
    final json = jsonDecode(row.data);
    if (json is! Map<String, Object?>) {
      throw const FormatException('Invalid session');
    }
    return Session.fromJson(json);
  }

  @override
  Future<void> save(Session session) => _database
      .into(_database.sessionRows)
      .insertOnConflictUpdate(
        SessionRow(id: _rowId, data: jsonEncode(session.toJson())),
      );
}
