const fs = require('node:fs');
const path = require('node:path');

class SqliteError extends Error {
  constructor(message, code) {
    super(message);
    this.name = 'SqliteError';
    this.code = code;
  }
}

function toSqlite(value) {
  if (typeof value === 'boolean') return value ? 1n : 0n;
  return Number.isSafeInteger(value) ? BigInt(value) : value;
}

function openDatabase(bindingPath, file) {
  const binding = require(bindingPath);
  if (!binding.isInitialized) {
    binding.setErrorConstructor(SqliteError);
    binding.isInitialized = true;
  }
  fs.mkdirSync(path.dirname(file), { recursive: true });
  const database = new binding.Database(file, file, false, false, false, 5000, null, null);

  const prepare = (sql) => database.prepare(sql, database, false);

  function select({ sql, args }) {
    const statement = prepare(sql);
    const columns = statement.columns().map((column) => column.name);
    return { columns, rows: statement.raw(true).all(...args.map(toSqlite)) };
  }

  function run({ sql, args }) {
    const statement = prepare(sql);
    const values = args.map(toSqlite);
    if (statement.reader) {
      statement.all(...values);
      return { changes: 0, lastId: 0 };
    }
    const { changes, lastInsertRowid } = statement.run(...values);
    return { changes, lastId: Number(lastInsertRowid) };
  }

  function batch({ statements, runs }) {
    const prepared = statements.map(prepare);
    for (const [index, args] of runs) prepared[index].run(...args.map(toSqlite));
    return null;
  }

  return { select, run, batch, close: () => database.close() };
}

module.exports = { openDatabase };
