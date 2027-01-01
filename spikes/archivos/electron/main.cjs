const { app, BrowserWindow, protocol, session } = require('electron');
const fs = require('node:fs/promises');
const path = require('node:path');

const webRoot = path.join(__dirname, '..', 'build', 'web');
const mimeTypes = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
  '.png': 'image/png',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
};

protocol.registerSchemesAsPrivileged([
  {
    scheme: 'app',
    privileges: { standard: true, secure: true, supportFetchAPI: true, stream: true },
  },
]);

async function serveFile(request) {
  const requested = decodeURIComponent(new URL(request.url).pathname);
  const file = path.normalize(path.join(webRoot, requested === '/' ? 'index.html' : requested));
  if (!file.startsWith(webRoot + path.sep)) return new Response(null, { status: 403 });
  try {
    const body = await fs.readFile(file);
    const type = mimeTypes[path.extname(file)] ?? 'application/octet-stream';
    return new Response(body, { headers: { 'content-type': type } });
  } catch {
    return new Response(null, { status: 404 });
  }
}

app.whenReady().then(() => {
  protocol.handle('app', serveFile);
  const filter = { urls: ['http://*/*', 'https://*/*', 'ws://*/*', 'wss://*/*'] };
  session.defaultSession.webRequest.onBeforeRequest(filter, (details, callback) => {
    console.log(`Conexion bloqueada: ${details.url}`);
    callback({ cancel: true });
  });
  const window = new BrowserWindow({ width: 1000, height: 760, title: 'Prueba de archivos' });
  window.webContents.on('console-message', (_event, _level, message) => console.log(message));
  window.loadURL('app://bundle/index.html');
});

app.on('window-all-closed', () => app.quit());
