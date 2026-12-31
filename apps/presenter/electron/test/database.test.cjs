const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { test } = require('node:test');
const { openDatabase } = require('../database.cjs');

const folder = fs.mkdtempSync(path.join(os.tmpdir(), 'fci-db-'));
const open = (name) => openDatabase(process.env.FCI_SQLITE, path.join(folder, 'new', name));

test('CA-02 lo guardado sigue ahí al volver a abrir', () => {
  const first = open('a.sqlite');
  first.run({ sql: 'CREATE TABLE t (n INTEGER, s TEXT, r REAL)', args: [] });
  const saved = first.run({ sql: 'INSERT INTO t VALUES (?, ?, ?)', args: [7, 'ñ', 1.5] });
  assert.deepEqual(saved, { changes: 1, lastId: 1 });
  first.close();
  const second = open('a.sqlite');
  assert.deepEqual(second.select({ sql: 'SELECT * FROM t WHERE n = ?', args: [7] }), {
    columns: ['n', 's', 'r'],
    rows: [[7, 'ñ', 1.5]],
  });
  second.close();
});

test('CA-02 los enteros se guardan como enteros', () => {
  const database = open('b.sqlite');
  const found = database.select({ sql: 'SELECT typeof(?), typeof(?), typeof(?)', args: [3, 'x', null] });
  assert.deepEqual(found.rows, [['integer', 'text', 'null']]);
  database.close();
});

test('CA-03 la búsqueda ignora mayúsculas y tildes', () => {
  const database = open('c.sqlite');
  database.run({
    sql: "CREATE VIRTUAL TABLE s USING fts5(t, tokenize = 'unicode61 remove_diacritics 2')",
    args: [],
  });
  database.batch({ statements: ['INSERT INTO s VALUES (?)'], runs: [[0, ['Mi Corazón']], [0, ['Otra']]] });
  const found = database.select({ sql: 'SELECT t FROM s WHERE s MATCH ?', args: ['corazon'] });
  assert.deepEqual(found.rows, [['Mi Corazón']]);
  database.close();
});

test('CA-02 un SQL inválido avisa y la base sigue sirviendo', () => {
  const database = open('d.sqlite');
  assert.throws(() => database.run({ sql: 'NADA', args: [] }), /syntax/);
  assert.deepEqual(database.select({ sql: 'SELECT 1 AS uno', args: [] }).rows, [[1]]);
  database.close();
});
