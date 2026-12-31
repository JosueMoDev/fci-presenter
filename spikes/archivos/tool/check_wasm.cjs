const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

const root = path.join(__dirname, '..');
const engine = path.join(root, 'build/web/assets/packages/pdfrx/assets');
const pending = new Map();
let nextId = 1;

const log = console.log;
console.log = () => {};

Object.assign(globalThis, {
  location: { href: 'app://bundle/worker' },
  pdfiumWasmUrl: 'pdfium.wasm',
  fetch: async () =>
    new Response(fs.readFileSync(path.join(engine, 'pdfium.wasm')), {
      headers: { 'content-type': 'application/wasm' },
    }),
  postMessage(message) {
    const waiting = pending.get(message.id);
    if (!waiting) return;
    pending.delete(message.id);
    message.status === 'success' ? waiting.resolve(message.result) : waiting.reject(new Error(JSON.stringify(message.error)));
  },
  self: globalThis,
});
vm.runInThisContext(fs.readFileSync(path.join(engine, 'pdfium_worker.js'), 'utf8'));

function send(command, parameters) {
  const id = nextId++;
  return new Promise((resolve, reject) => {
    pending.set(id, { resolve, reject });
    globalThis.onmessage({ data: { id, command, parameters } });
  });
}

const read = (name) => new Uint8Array(fs.readFileSync(path.join(root, 'assets', name))).buffer;

async function main() {
  await send('init', {});
  log('OK    motor listo, V8', process.versions.v8);
  const opened = await send('loadDocumentFromData', { data: read('largo.pdf'), useProgressiveLoading: false });
  log('OK    abre', opened.pages?.length, 'paginas');
  const times = [];
  let colored = 0;
  const memory = [];
  for (let pageIndex = 0; pageIndex < opened.pages.length; pageIndex++) {
    const start = performance.now();
    const drawn = await send('renderPage', {
      docHandle: opened.docHandle, formHandle: opened.formHandle, pageIndex, renderId: pageIndex + 1,
      x: 0, y: 0, width: 1920, height: 1080, fullWidth: 1920, fullHeight: 1080,
      backgroundColor: 0xffffffff, rotation: 0, annotationRenderingMode: 2, flags: 0,
    });
    times.push(performance.now() - start);
    const pixels = new Uint8Array(drawn.imageData);
    if (pixels.length === 1920 * 1080 * 4 && pixels[0] !== 255) colored++;
    if (pageIndex % 50 === 49) memory.push(Math.round(process.memoryUsage().rss / 1048576));
  }
  times.sort((a, b) => a - b);
  log('OK    dibuja', colored, 'paginas a 1920x1080, mediana', times[100].toFixed(1), 'ms, peor', times[199].toFixed(1), 'ms');
  log('      memoria (MB) cada 50 paginas:', memory.join(' '));
  for (const name of ['clave.pdf', 'danado.pdf']) {
    const answer = await send('loadDocumentFromData', { data: read(name) }).catch((error) => ({ error: error.message }));
    log('     ', name, JSON.stringify(answer).slice(0, 160));
  }
  const unlocked = await send('loadDocumentFromData', { data: read('clave.pdf'), password: 'secreto' });
  log('OK    con la clave correcta abre', unlocked.pages?.length, 'paginas');
}

main().then(() => process.exit(0), (error) => { console.error('FALLO', error); process.exit(1); });
