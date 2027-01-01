import 'dart:convert';

import 'package:core/core.dart';
import 'package:infrastructure/src/database/library_database.dart';

class DriftSettingsStore implements SettingsStore {
  const new(this._database);

  static const _rowId = 3;

  final LibraryDatabase _database;

  @override
  Future<AppSettings> load() async {
    final row = await (_database.select(
      _database.sessionRows,
    )..where((table) => table.id.equals(_rowId))).getSingleOrNull();
    if (row == null) return const AppSettings();
    final json = jsonDecode(row.data);
    if (json is! Map<String, Object?>) {
      throw const FormatException('Invalid settings');
    }
    return AppSettings.fromJson(json);
  }

  @override
  Future<void> save(AppSettings settings) => _database
      .into(_database.sessionRows)
      .insertOnConflictUpdate(
        SessionRow(id: _rowId, data: jsonEncode(settings.toJson())),
      );
}
