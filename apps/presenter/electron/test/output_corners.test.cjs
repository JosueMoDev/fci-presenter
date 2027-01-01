const assert = require('node:assert');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');

test('027 CA-27 la ventana de salida tiene las esquinas rectas', () => {
  const main = fs.readFileSync(path.join(__dirname, '..', 'main.cjs'), 'utf8');
  const options = main.match(/createWindow\('output', \{([\s\S]*?)\}\)/)?.[1] ?? '';
  assert.match(options, /frame: false/);
  assert.match(options, /roundedCorners: false/);
});
