import 'dart:convert';

import 'package:core/core.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:infrastructure/electron.dart';
import 'package:test/test.dart';

class _User implements QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) =>
      Future.value();
}

class _FakeShell {
  final _database = NativeDatabase.memory(
    setup: (database) => database.execute('PRAGMA user_version = 0'),
  );
  int batches = 0;
  int _version = 0;

  Future<Object?> request(String name, [Object? argument]) async =>
      jsonDecode(jsonEncode(await _answer(name, argument)));

  Future<Object?> _answer(String name, Object? argument) async {
    await _database.ensureOpen(_User());
    switch (argument) {
      case {'sql': final String sql} when sql.contains('user_version'):
        final value = RegExp(r'= (\d+)').firstMatch(sql)?.group(1);
        if (value != null) _version = int.parse(value);
        return name == 'database.select'
            ? {
                'columns': ['user_version'],
                'rows': [
                  [_version],
                ],
              }
            : {'changes': 0, 'lastId': 0};
      case {'sql': final String sql, 'args': final List<Object?> args}
          when name == 'database.select':
        final rows = await _database.runSelect(sql, args);
        return {
          'columns': rows.firstOrNull?.keys.toList() ?? <String>[],
          'rows': [for (final row in rows) row.values.toList()],
        };
      case {'sql': final String sql, 'args': final List<Object?> args}:
        await _database.runCustom(sql, args);
        return {'changes': 1, 'lastId': 1};
      case {
        'statements': final List<String> statements,
        'runs': final List<Object?> runs,
      }:
        batches++;
        for (final run in runs) {
          if (run case [final int index, final List<Object?> args]) {
            await _database.runCustom(statements[index], args);
          }
        }
        return null;
    }
    throw StateError('Unknown request: $name');
  }
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('CA-02 los ajustes siguen ahí al volver a abrir', () async {
    final shell = _FakeShell();
    const settings = AppSettings(appearance: Appearance.dark);
    await ElectronLibrary(shell.request).settings.save(settings);
    expect(await ElectronLibrary(shell.request).settings.load(), settings);
  });

  test('CA-02 CA-03 guarda, busca sin tildes y borra canciones', () async {
    final shell = _FakeShell();
    final songs = ElectronLibrary(shell.request).songs;
    const song = Song(
      id: 'uno',
      title: 'Canta mi alma',
      lyrics: 'Con todo el corazón\n\nPara siempre',
      artists: ['Ana Ruiz'],
    );
    await songs.save(song);
    expect(await songs.find('uno'), song);
    final found = await songs.search('CORAZON').first;
    expect(found.map((match) => match.song.id), ['uno']);
    await songs.delete('uno');
    expect(await songs.search('corazon').first, isEmpty);
  });
}
