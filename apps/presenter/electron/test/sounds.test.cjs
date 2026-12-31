const test = require('node:test');
const assert = require('node:assert');
const path = require('node:path');
const { createFileServer } = require('../files.cjs');

test('039 CA-10 the buzzer is served as a sound', async () => {
  const serve = createFileServer({ webRoot: path.join(__dirname, '../..') });
  const response = await serve(new Request('http://app/assets/sounds/buzzer.wav'));
  assert.equal(response.status, 200);
  assert.equal(response.headers.get('content-type'), 'audio/wav');
  const bytes = Buffer.from(await response.arrayBuffer());
  assert.equal(bytes.toString('ascii', 0, 4), 'RIFF');
  assert.equal(bytes.readUInt32LE(40) / bytes.readUInt32LE(28), 2);
});
