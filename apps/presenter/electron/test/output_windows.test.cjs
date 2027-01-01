const assert = require('node:assert/strict');
const { EventEmitter } = require('node:events');
const { beforeEach, test } = require('node:test');
const { describeDisplays } = require('../displays.cjs');
const { OutputWindows } = require('../output_windows.cjs');

class FakeWindow extends EventEmitter {
  constructor() {
    super();
    this.sent = [];
    this.opacity = 0;
    this.destroyed = false;
    this.webContents = Object.assign(new EventEmitter(), {
      send: (_channel, _name, content) => this.sent.push(content),
      reload: () => {
        this.reloads = (this.reloads ?? 0) + 1;
      },
    });
  }
  setOpacity(value) {
    this.opacity = value;
  }
  isDestroyed() {
    return this.destroyed;
  }
  destroy() {
    this.destroyed = true;
    this.emit('closed');
  }
}

let windows;
let placed;
let outputs;

beforeEach(() => {
  windows = [];
  placed = [];
  outputs = new OutputWindows({
    createWindow: () => {
      const window = new FakeWindow();
      windows.push(window);
      return window;
    },
    place: (window, id) => placed.push([windows.indexOf(window), id]),
  });
});

async function openReady(id, content) {
  const opening = outputs.open(id, content);
  const window = windows[placed.at(-1)[0]];
  outputs.receive(window.webContents, 'ready');
  outputs.receive(window.webContents, 'painted');
  assert.equal(await opening, true);
  return window;
}

test('CA-07 no se ve hasta haber dibujado lo suyo', async () => {
  const opening = outputs.open('a', 'uno');
  const [window] = windows;
  assert.deepEqual(window.sent, []);
  outputs.receive(window.webContents, 'ready');
  assert.deepEqual(window.sent, ['uno']);
  assert.equal(window.opacity, 0);
  outputs.receive(window.webContents, 'painted');
  await opening;
  assert.equal(window.opacity, 1);
});

test('CA-07 cada salida recibe solo lo suyo', async () => {
  const first = await openReady('a', 'uno');
  const second = await openReady('b', 'dos');
  outputs.update('b', 'tres');
  assert.deepEqual(first.sent, ['uno']);
  assert.deepEqual(second.sent, ['dos', 'tres']);
});

test('CA-08 cerrar una no toca las demás', async () => {
  const first = await openReady('a', 'uno');
  const second = await openReady('b', 'dos');
  outputs.close('a');
  assert.ok(first.destroyed);
  assert.ok(!second.destroyed);
  outputs.update('a', 'nada');
  assert.deepEqual(first.sent, ['uno']);
});

test('CA-08 una salida que falla se recupera con lo último', async () => {
  const window = await openReady('a', 'uno');
  outputs.update('a', 'dos');
  window.webContents.emit('render-process-gone');
  outputs.update('a', 'tres');
  assert.equal(window.reloads, 1);
  assert.deepEqual(window.sent, ['uno', 'dos']);
  outputs.receive(window.webContents, 'ready');
  assert.deepEqual(window.sent, ['uno', 'dos', 'tres']);
});

test('CA-08 cerrar mientras abre no la deja a la vista', async () => {
  const opening = outputs.open('a', 'uno');
  outputs.close('a');
  assert.equal(await opening, false);
  assert.equal(windows[0].opacity, 0);
});

test('CA-05 describe las pantallas y distingue la integrada', () => {
  const display = { label: '', size: { width: 960, height: 540 }, scaleFactor: 2 };
  assert.deepEqual(
    describeDisplays([{ ...display, id: 1, internal: true }, { ...display, id: 2, internal: false }], 1),
    [
      { id: '1', name: 'Pantalla 1', width: 1920, height: 1080, hasOperator: true, isBuiltIn: true },
      { id: '2', name: 'Pantalla 2', width: 1920, height: 1080, hasOperator: false, isBuiltIn: false },
    ],
  );
});
