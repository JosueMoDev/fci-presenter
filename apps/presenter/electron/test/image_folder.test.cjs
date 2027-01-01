const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { beforeEach, test } = require('node:test');
const { ImageFolder } = require('../image_folder.cjs');

let root;
let images;

const locationAt = (name) => {
  const base = path.join(root, name);
  return { path: base, folder: path.join(base, 'fci', 'assets') };
};

const write = (file, text) => {
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, text);
  return file;
};

beforeEach(() => {
  root = fs.realpathSync(fs.mkdtempSync(path.join(os.tmpdir(), 'fci-images-')));
  for (const name of ['old', 'new']) fs.mkdirSync(path.join(root, name));
  images = new ImageFolder();
});

test('CA-09 abrir crea la carpeta y cuenta solo imágenes', () => {
  const location = locationAt('old');
  assert.deepEqual(images.open(location), { path: location.folder, imageCount: 0, fileCount: 0 });
  write(path.join(location.folder, 'b.JPG'), 'b');
  write(path.join(location.folder, 'A.png'), 'a');
  write(path.join(location.folder, 'nota.txt'), 'x');
  write(path.join(location.folder, '.DS_Store'), 'x');
  assert.deepEqual(images.images(), ['A.png', 'b.JPG']);
  assert.equal(images.inspect(location).fileCount, 3);
});

test('CA-09 una carpeta que no existe no está disponible', () => {
  const location = locationAt('missing');
  assert.deepEqual(images.open(location), { path: location.folder });
  assert.equal(images.images(), null);
});

test('CA-09 agregar no reemplaza una imagen con el mismo nombre', async () => {
  images.open(locationAt('old'));
  const one = write(path.join(root, 'one', 'x.png'), 'one');
  const other = write(path.join(root, 'two', 'x.png'), 'two');
  assert.equal(await images.add(one), 'x.png');
  assert.equal(await images.add(one), 'x.png');
  assert.equal(await images.add(other), 'x (2).png');
  assert.equal(await images.add(write(path.join(root, 'n.txt'), 'n')), null);
  assert.deepEqual(images.images(), ['x (2).png', 'x.png']);
});

test('CA-09 no lee ni borra fuera de la carpeta', () => {
  images.open(locationAt('old'));
  const outside = write(path.join(root, 'old', 'fci', 'fuera.png'), 'x');
  assert.equal(images.fileNamed('../fuera.png'), null);
  assert.equal(images.delete('../fuera.png'), false);
  assert.ok(fs.existsSync(outside));
});

test('CA-09 cambiar de carpeta copia todo y luego quita lo anterior', async () => {
  const [from, to] = [locationAt('old'), locationAt('new')];
  images.open(from);
  write(path.join(from.folder, 'a.png'), 'a');
  write(path.join(to.folder, 'a.png'), 'distinta');
  const progress = [];
  const copy = await images.copy({ from, to }, (value) => progress.push(value));
  assert.deepEqual(copy.newNames, { 'a.png': 'a (2).png' });
  assert.deepEqual(progress, [1]);
  assert.equal(await images.removeOriginals(copy), true);
  assert.ok(!fs.existsSync(path.join(root, 'old', 'fci')));
  assert.ok(fs.existsSync(path.join(root, 'old')));
});

test('CA-09 deshacer quita solo lo que se copió', async () => {
  const [from, to] = [locationAt('old'), locationAt('new')];
  images.open(from);
  write(path.join(from.folder, 'a.png'), 'a');
  images.undo(await images.copy({ from, to }, () => {}));
  assert.ok(!fs.existsSync(path.join(root, 'new', 'fci')));
  assert.deepEqual(images.images(), ['a.png']);
});

test('CA-09 no borra los originales si la copia cambió o hay subcarpetas', async () => {
  const [from, to] = [locationAt('old'), locationAt('new')];
  images.open(from);
  write(path.join(from.folder, 'a.png'), 'a');
  const copy = await images.copy({ from, to }, () => {});
  write(path.join(to.folder, 'a.png'), 'dañada');
  assert.equal(await images.removeOriginals(copy), false);
  assert.equal(await images.removeOriginals({ ...copy, hasSubfolders: true }), false);
  assert.deepEqual(images.images(), ['a.png']);
});

test('033 CA-11 guarda por partes los archivos del servicio', () => {
  const name = 'servicio-12ab.pdf';
  const part = (text, isFirst) => ({
    name,
    data: Buffer.from(text).toString('base64'),
    isFirst,
  });
  assert.equal(images.append(part('uno', true)), false);
  images.open(locationAt('old'));
  assert.equal(images.append(part('dos', false)), false);
  assert.equal(images.append(part('uno', true)), true);
  assert.equal(images.append(part('dos', false)), true);
  assert.equal(fs.readFileSync(images.fileNamed(name), 'utf8'), 'unodos');
  assert.equal(images.append(part('otro', true)), false);
  assert.equal(fs.readFileSync(images.fileNamed(name), 'utf8'), 'unodos');
  assert.equal(images.delete(name), true);
});

test('033 los archivos del servicio no son imágenes de fondo', () => {
  images.open(locationAt('old'));
  const data = Buffer.from('x').toString('base64');
  assert.equal(images.append({ name: 'servicio-1.jpg', data, isFirst: true }), true);
  assert.deepEqual(images.images(), []);
  for (const name of ['../servicio-1.pdf', 'foto.jpg', 'x.pdf']) {
    assert.equal(images.append({ name, data, isFirst: true }), false);
  }
});
