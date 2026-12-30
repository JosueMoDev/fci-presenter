import 'dart:convert';

import 'package:core/core.dart';
import 'package:infrastructure/src/database/library_database.dart';

class DriftBibleSettingsStore implements BibleSettingsStore {
  const new(this._database);

  static const _rowId = 2;

  final LibraryDatabase _database;

  @override
  Future<BibleSettings> load() async {
    final row = await (_database.select(
      _database.sessionRows,
    )..where((table) => table.id.equals(_rowId))).getSingleOrNull();
    if (row == null) return const BibleSettings();
    final json = jsonDecode(row.data);
    if (json is! Map<String, Object?>) return const BibleSettings();
    return BibleSettings.fromJson(json);
  }

  @override
  Future<void> save(BibleSettings settings) => _database
      .into(_database.sessionRows)
      .insertOnConflictUpdate(
        SessionRow(id: _rowId, data: jsonEncode(settings.toJson())),
      );
}
