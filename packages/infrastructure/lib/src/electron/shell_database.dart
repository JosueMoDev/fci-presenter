import 'package:drift/backends.dart';
import 'package:infrastructure/src/electron/shell_request.dart';

class ShellDatabase extends DelegatedDatabase {
  new(ShellRequest request)
    : super(_ShellDelegate(request), isSequential: true);
}

class _ShellDelegate extends DatabaseDelegate {
  new(this._request);

  final ShellRequest _request;

  @override
  bool isOpen = false;

  @override
  TransactionDelegate get transactionDelegate => const NoTransactionDelegate();

  @override
  late final DbVersionDelegate versionDelegate = _ShellVersion(this);

  @override
  Future<void> open(QueryExecutorUser db) async => isOpen = true;

  @override
  Future<QueryResult> runSelect(String statement, List<Object?> args) async {
    final found = await _request('database.select', {
      'sql': statement,
      'args': args,
    });
    return switch (found) {
      {
        'columns': final List<Object?> columns,
        'rows': final List<Object?> rows,
      } =>
        QueryResult(columns.cast<String>(), [
          for (final row in rows)
            if (row is List<Object?>) row,
        ]),
      _ => throw const FormatException('Invalid query result'),
    };
  }

  @override
  Future<int> runInsert(String statement, List<Object?> args) =>
      _run(statement, args, 'lastId');

  @override
  Future<int> runUpdate(String statement, List<Object?> args) =>
      _run(statement, args, 'changes');

  @override
  Future<void> runCustom(String statement, List<Object?> args) =>
      _run(statement, args, 'changes');

  @override
  Future<void> runBatched(BatchedStatements statements) =>
      _request('database.batch', {
        'statements': statements.statements,
        'runs': [
          for (final run in statements.arguments)
            [run.statementIndex, run.arguments],
        ],
      });

  Future<int> _run(String sql, List<Object?> args, String result) async {
    final done = await _request('database.run', {'sql': sql, 'args': args});
    return switch (done) {
      {'changes': final int changes} when result == 'changes' => changes,
      {'lastId': final int lastId} => lastId,
      _ => throw const FormatException('Invalid statement result'),
    };
  }
}

class _ShellVersion extends DynamicVersionDelegate {
  new(this._delegate);

  final _ShellDelegate _delegate;

  @override
  Future<int> get schemaVersion async {
    final result = await _delegate.runSelect('PRAGMA user_version', const []);
    return switch (result.rows) {
      [[final int version]] => version,
      _ => throw const FormatException('Invalid schema version'),
    };
  }

  @override
  Future<void> setSchemaVersion(int version) =>
      _delegate.runCustom('PRAGMA user_version = $version', const []);
}
