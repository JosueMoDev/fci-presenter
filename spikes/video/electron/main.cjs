const { app, BrowserWindow, protocol, screen, session } = require('electron');
const { rmSync } = require('node:fs');
const fs = require('node:fs/promises');
const path = require('node:path');
const { convert } = require('./convert.cjs');
const { serveVideo } = require('./ranges.cjs');

const root = app.isPackaged ? process.resourcesPath : path.join(__dirname, '..');
const webRoot = app.isPackaged ? path.join(root, 'web') : path.join(root, 'build', 'web');
const samples = path.join(root, 'muestras');
const converted = new Map();
const mimeTypes = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
  '.png': 'image/png',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
};

app.commandLine.appendSwitch('autoplay-policy', 'no-user-gesture-required');
app.commandLine.appendSwitch('enable-features', 'PlatformHEVCDecoderSupport');

protocol.registerSchemesAsPrivileged([
  {
    scheme: 'app',
    privileges: { standard: true, secure: true, supportFetchAPI: true, stream: true },
  },
]);

async function respond(request) {
  const requested = decodeURIComponent(new URL(request.url).pathname);
  try {
    if (requested === '/__muestras') {
      const names = (await fs.readdir(samples)).filter((name) => /^[^.].*\.(mp4|mov|m4v)$/i.test(name));
      return Response.json(names.sort());
    }
    if (requested.startsWith('/__convertir/')) {
      const result = await convert(path.join(samples, path.basename(requested)));
      if (result.error) return Response.json({ error: result.error });
      const name = `${converted.size}.mov`;
      converted.set(name, result.file);
      return Response.json({ video: `/__convertidos/${name}` });
    }
    if (requested.startsWith('/__convertidos/')) {
      return await serveVideo(converted.get(path.basename(requested)), request.headers.get('range'));
    }
    if (requested.startsWith('/__muestras/')) {
      const file = path.join(samples, path.basename(requested));
      return await serveVideo(file, request.headers.get('range'));
    }
    const file = path.join(webRoot, requested === '/' ? 'index.html' : requested);
    if (!file.startsWith(webRoot + path.sep)) return new Response(null, { status: 403 });
    const type = mimeTypes[path.extname(file)] ?? 'application/octet-stream';
    return new Response(await fs.readFile(file), { headers: { 'content-type': type } });
  } catch {
    return new Response(null, { status: 404 });
  }
}

function openWindow(options, query = '') {
  const window = new BrowserWindow({
    backgroundColor: '#000000',
    ...options,
    webPreferences: { backgroundThrottling: false },
  });
  window.webContents.on('console-message', (_event, _level, message) => console.log(message));
  window.loadURL(`app://bundle/index.html${query}`);
  return window;
}

function openOutputs() {
  const main = screen.getPrimaryDisplay();
  const others = screen.getAllDisplays().filter((display) => display.id !== main.id);
  for (const number of [1, 2]) {
    const display = others[number - 1];
    const place = display
      ? { ...display.bounds, frame: false, enableLargerThanScreen: true }
      : { x: main.workArea.x + (number - 1) * 660, y: main.workArea.y, width: 640, height: 390 };
    openWindow({ title: `Salida ${number}`, ...place }, `?salida=${number}`);
  }
}

app.whenReady().then(() => {
  protocol.handle('app', respond);
  const filter = { urls: ['http://*/*', 'https://*/*', 'ws://*/*', 'wss://*/*'] };
  session.defaultSession.webRequest.onBeforeRequest(filter, (details, callback) => {
    console.log(`Conexion bloqueada: ${details.url}`);
    callback({ cancel: true });
  });
  openOutputs();
  const panel = openWindow({ width: 1000, height: 820, title: 'Prueba de video' });
  panel.on('closed', () => app.quit());
});

app.on('will-quit', () => {
  for (const file of converted.values()) {
    rmSync(path.dirname(file), { recursive: true, force: true });
  }
});

app.on('window-all-closed', () => app.quit());
