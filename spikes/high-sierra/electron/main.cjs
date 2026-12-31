const { app, BrowserWindow, ipcMain, protocol, screen, session } = require('electron');
const fs = require('node:fs/promises');
const path = require('node:path');

const webRoot = app.isPackaged
  ? path.join(process.resourcesPath, 'web')
  : path.join(__dirname, '..', 'build', 'web');

const mimeTypes = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
  '.jpg': 'image/jpeg',
  '.png': 'image/png',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
};

let operatorWindow = null;
let outputWindow = null;
const blockedRequests = [];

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

function blockNetwork() {
  const filter = { urls: ['http://*/*', 'https://*/*', 'ws://*/*', 'wss://*/*'] };
  session.defaultSession.webRequest.onBeforeRequest(filter, (details, callback) => {
    blockedRequests.push(details.url);
    callback({ cancel: true });
  });
}

function createWindow(role, options) {
  const window = new BrowserWindow({
    backgroundColor: '#000000',
    show: false,
    ...options,
    webPreferences: {
      preload: path.join(__dirname, 'preload.cjs'),
      backgroundThrottling: false,
    },
  });
  window.webContents.setWindowOpenHandler(() => ({ action: 'deny' }));
  window.loadURL(`app://bundle/index.html?role=${role}`);
  return window;
}

function openOperator() {
  operatorWindow = createWindow('operator', { width: 1000, height: 780, title: 'Operador' });
  operatorWindow.once('ready-to-show', () => operatorWindow.show());
  operatorWindow.on('closed', () => {
    operatorWindow = null;
    app.quit();
  });
  return operatorWindow;
}

function openOutput(displayId) {
  closeOutput();
  const displays = screen.getAllDisplays();
  const display = displays.find((candidate) => candidate.id === displayId) ?? displays[0];
  const operatorDisplay = screen.getDisplayMatching(operatorWindow.getBounds());
  const coversOperator = display.id === operatorDisplay.id;
  const placement = coversOperator
    ? { x: display.workArea.x + 40, y: display.workArea.y + 40, width: 800, height: 450 }
    : { ...display.bounds, frame: false, enableLargerThanScreen: true, hasShadow: false };
  const created = createWindow('output', { ...placement, title: 'Salida', focusable: coversOperator });
  outputWindow = created;
  created.once('ready-to-show', () => {
    if (!coversOperator) {
      created.setAlwaysOnTop(true, 'screen-saver');
      created.setBounds(display.bounds);
    }
    created.showInactive();
  });
  created.on('closed', () => {
    if (outputWindow === created) outputWindow = null;
  });
  return created;
}

function closeOutput() {
  outputWindow?.destroy();
  outputWindow = null;
}

function describeDisplays() {
  return screen.getAllDisplays().map((display) => ({
    id: display.id,
    label: display.label || `Pantalla ${display.id}`,
    width: display.size.width,
    height: display.size.height,
    scale: display.scaleFactor,
    hertz: display.displayFrequency,
    isPrimary: display.id === screen.getPrimaryDisplay().id,
  }));
}

function describeEnvironment() {
  const gpu = app.getGPUFeatureStatus();
  return {
    macos: process.getSystemVersion(),
    chromium: process.versions.chrome,
    compositing: gpu.gpu_compositing,
    webgl: gpu.webgl2 ?? gpu.webgl,
    blockedRequests: blockedRequests.length,
    outputBounds: outputWindow?.getBounds() ?? null,
  };
}

const requests = {
  displays: describeDisplays,
  environment: describeEnvironment,
  openOutput: (displayId) => {
    openOutput(Number(displayId));
    return null;
  },
  closeOutput: () => {
    closeOutput();
    return null;
  },
};

ipcMain.handle('request', (_event, name, argument) =>
  JSON.stringify(requests[name](argument)),
);

ipcMain.on('message', (event, message) => {
  const fromOperator = event.sender === operatorWindow?.webContents;
  const target = fromOperator ? outputWindow : operatorWindow;
  target?.webContents.send('message', message);
});

app.whenReady().then(async () => {
  protocol.handle('app', serveFile);
  blockNetwork();
  openOperator();
  if (process.env.SPIKE_SELFTEST) {
    const { runSelfTest } = require('./selftest.cjs');
    await runSelfTest({ operatorWindow, openOutput, describeEnvironment, describeDisplays, blockedRequests });
  }
});

app.on('window-all-closed', () => app.quit());
