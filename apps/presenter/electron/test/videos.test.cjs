const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { beforeEach, test } = require('node:test');
const { createFileServer } = require('../files.cjs');
const { ImageFolder } = require('../image_folder.cjs');
const { VideoConverter } = require('../video_converter.cjs');

const name = 'servicio-1.mp4';
const into = 'servicio-2.mov';

let folder;
let images;

const box = (type, content = '') => {
  const header = Buffer.alloc(8);
  header.writeUInt32BE(8 + content.length, 0);
  header.write(type, 4, 'latin1');
  return Buffer.concat([header, Buffer.from(content)]);
};
const movie = Buffer.concat([box('ftyp', 'isom'), box('mdat', '0123456789'), box('moov', 'x')]);

const write = (file, content) => fs.writeFileSync(path.join(folder, file), content);
const exists = (file) => fs.existsSync(path.join(folder, file));

function converterWith(script, options = {}) {
  const tool = path.join(path.dirname(folder), 'tool.sh');
  fs.writeFileSync(tool, `#!/bin/sh\n${script}\n`, { mode: 0o755 });
  return new VideoConverter((file) => images.fileNamed(file), { tool, ...options });
}

beforeEach(() => {
  const base = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), 'fci-videos-')));
  folder = path.join(base, 'fci', 'assets');
  images = new ImageFolder();
  images.open({ path: base, folder });
});

async function ask(range) {
  const serve = createFileServer({ webRoot: '/no', imageFolder: images, pickedFiles: new Map() });
  const headers = range ? { range } : {};
  return serve(new Request(`http://bundle/__images/${name}`, { headers }));
}

test('034 CA-13 entrega el video por partes, para poder saltar', async () => {
  write(name, '0123456789');
  const part = await ask('bytes=2-4');
  assert.equal(part.status, 206);
  assert.equal(part.headers.get('content-range'), 'bytes 2-4/10');
  assert.equal(await part.text(), '234');
  assert.equal(await (await ask('bytes=7-')).text(), '789');
  assert.equal(await (await ask('bytes=-2')).text(), '89');
  const whole = await ask();
  assert.equal(whole.status, 200);
  assert.equal(whole.headers.get('accept-ranges'), 'bytes');
  assert.equal(await whole.text(), '0123456789');
  assert.equal((await ask('bytes=10-')).status, 416);
});

test('034 CA-08 un video que ya no está responde que no existe', async () => {
  assert.equal((await ask('bytes=0-')).status, 404);
});

test('034 CA-01 el video no es una imagen de fondo', () => {
  write(name, 'x');
  assert.deepEqual(images.images(), []);
});

test('034 CA-08 solo ofrece convertir un video completo', async () => {
  const converter = converterWith('exit 0');
  assert.equal(await converter.canConvert(name), false);
  write(name, movie);
  assert.equal(await converter.canConvert(name), true);
  write(name, movie.subarray(0, movie.length - 1));
  assert.equal(await converter.canConvert(name), false);
  write(name, Buffer.concat([box('ftyp', 'isom'), box('mdat', '0123')]));
  assert.equal(await converter.canConvert(name), false);
  write(name, 'no es un video');
  assert.equal(await converter.canConvert(name), false);
});

test('034 CA-08 sin el convertidor del sistema no lo ofrece', async () => {
  write(name, movie);
  const converter = new VideoConverter((file) => images.fileNamed(file), { tool: '/no/existe' });
  assert.equal(await converter.canConvert(name), false);
});

test('034 CA-09 convierte sin tocar el original', async () => {
  write(name, movie);
  const converter = converterWith('cp "$4" "$6"');
  assert.equal(await converter.convert({ name, into }), true);
  assert.deepEqual(fs.readFileSync(path.join(folder, into)), movie);
  assert.deepEqual(fs.readFileSync(path.join(folder, name)), movie);
});

test('034 CA-09 si falla, o no entrega nada, no deja restos', async () => {
  write(name, movie);
  const failing = converterWith('echo a > "$6"; exit 1');
  assert.equal(await failing.convert({ name, into }), false);
  assert.equal(exists(into), false);
  assert.equal(await converterWith('exit 0').convert({ name, into }), false);
});

test('034 CA-09 se puede cancelar y tiene un límite de tiempo', async () => {
  write(name, movie);
  const slow = 'echo a > "$6"; exec sleep 30';
  const converter = converterWith(slow);
  const conversion = converter.convert({ name, into });
  while (!exists(into)) await new Promise((resolve) => setTimeout(resolve, 10));
  assert.equal(await converter.convert({ name, into: 'servicio-3.mov' }), false);
  converter.cancel();
  assert.equal(await conversion, false);
  assert.equal(exists(into), false);
  const limited = converterWith(slow, { longestWait: 200 });
  assert.equal(await limited.convert({ name, into }), false);
  assert.equal(exists(into), false);
});

test('034 CA-10 solo convierte archivos de la app', async () => {
  const converter = converterWith('cp "$4" "$6"');
  write(name, movie);
  assert.equal(await converter.convert({ name: '../otro.mp4', into }), false);
  assert.equal(await converter.convert({ name, into: '/tmp/otro.mov' }), false);
  assert.equal(await converter.canConvert('/etc/passwd'), false);
});
