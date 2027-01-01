const {
  app,
  BrowserWindow,
  dialog,
  ipcMain,
  Menu,
  nativeTheme,
  protocol,
  screen,
  session,
  shell,
} = require('electron');
const os = require('node:os');
const path = require('node:path');
const { openDatabase } = require('./database.cjs');
const { describeDisplays, placeOutput } = require('./displays.cjs');
const { createFileServer } = require('./files.cjs');
const { describeGraphics, measureWindow } = require('./graphics_report.cjs');
const { ImageFolder } = require('./image_folder.cjs');
const { OutputWindows } = require('./output_windows.cjs');
const { VideoConverter } = require('./video_converter.cjs');

const closeAnswerTime = 5000;
const development = app.isPackaged ? {} : process.env;
const resources = app.isPackaged ? process.resourcesPath : development.FCI_RESOURCES;
const dataFolder =
  development.FCI_DATA_FOLDER ?? path.join(app.getPath('appData'), 'FCI Presenter');
const home = development.FCI_HOME ?? os.homedir();

app.setPath('userData', path.join(dataFolder, 'electron'));
app.commandLine.appendSwitch('autoplay-policy', 'no-user-gesture-required');
app.commandLine.appendSwitch('enable-features', 'PlatformHEVCDecoderSupport');

protocol.registerSchemesAsPrivileged([
  {
    scheme: 'app',
    privileges: { standard: true, secure: true, supportFetchAPI: true, stream: true },
  },
]);

const imageFolder = new ImageFolder();
const videoConverter = new VideoConverter((name) => imageFolder.fileNamed(name));
const pickedFiles = new Map();
let database = null;
let operatorWindow = null;
let outputs = null;
let canClose = false;
let closeTimer = null;

function createWindow(role, options) {
  const window = new BrowserWindow({
    backgroundColor: '#000000',
    show: false,
    ...options,
    webPreferences: {
      preload: path.join(__dirname, 'preload.cjs'),
      backgroundThrottling: false,
      spellcheck: false,
    },
  });
  window.webContents.setWindowOpenHandler(() => ({ action: 'deny' }));
  window.webContents.on('will-navigate', (event) => event.preventDefault());
  window.on('page-title-updated', (event) => event.preventDefault());
  window.loadURL(`app://bundle/index.html?role=${role}`);
  return window;
}

const createOutputWindow = () =>
  createWindow('output', {
    title: 'Salida',
    frame: false,
    focusable: false,
    hasShadow: false,
    roundedCorners: false,
    resizable: false,
    fullscreenable: false,
    enableLargerThanScreen: true,
    opacity: 0,
  });

const operatorDisplay = () => screen.getDisplayMatching(operatorWindow.getBounds());

function placeWindow(window, id) {
  const display = screen.getAllDisplays().find((candidate) => String(candidate.id) === id);
  const hasOperator = display !== undefined && display.id === operatorDisplay().id;
  placeOutput(window, display, hasOperator);
  if (hasOperator) operatorWindow.moveTop();
}

function currentDisplays() {
  const described = describeDisplays(screen.getAllDisplays(), operatorDisplay().id);
  if (!development.FCI_INCLUDE_BUILT_IN) return described;
  return described.map((display) => ({ ...display, isBuiltIn: false }));
}

function displaysChanged() {
  if (!operatorWindow) return;
  outputs.placeAll();
  tellOperator('displaysChanged', currentDisplays());
}

const tellOperator = (name, argument) =>
  operatorWindow?.webContents.send('message', name, JSON.stringify(argument ?? null));

async function chooseFolder() {
  const { canceled, filePaths } = await dialog.showOpenDialog(operatorWindow, {
    message: 'Elige dónde guardar las imágenes para proyectar',
    buttonLabel: 'Elegir',
    properties: ['openDirectory', 'createDirectory'],
  });
  return canceled ? null : filePaths[0];
}

async function pickFiles(filter, { button = 'Agregar', isSingle = false } = {}) {
  const { canceled, filePaths } = await dialog.showOpenDialog(operatorWindow, {
    buttonLabel: button,
    filters: [filter],
    properties: isSingle ? ['openFile'] : ['openFile', 'multiSelections'],
  });
  pickedFiles.clear();
  if (canceled) return [];
  return filePaths.map((file, index) => {
    pickedFiles.set(String(index), file);
    return { id: String(index), name: path.basename(file) };
  });
}

const imageFilter = { name: 'Imágenes', extensions: ['jpg', 'jpeg', 'png'] };
const songFilter = { name: 'Canciones', extensions: ['json'] };
const serviceFilter = {
  name: 'PDF, imágenes y video',
  extensions: ['pdf', ...imageFilter.extensions, 'mp4', 'mov', 'm4v'],
};

const requests = {
  'database.select': (query) => database.select(query),
  'database.run': (query) => database.run(query),
  'database.batch': (statements) => database.batch(statements),
  'displays.list': () => {
    outputs.closeAll();
    outputs.prepare();
    return currentDisplays();
  },
  'outputs.open': ({ id, content }) => outputs.open(id, JSON.stringify(content)),
  'outputs.update': ({ id, content }) => outputs.update(id, JSON.stringify(content)),
  'outputs.close': (id) => outputs.close(id),
  'folders.home': () => home,
  'folders.choose': chooseFolder,
  'folders.reveal': async (folder) => (await shell.openPath(folder)) === '',
  'images.inspect': (location) => imageFolder.inspect(location),
  'images.open': (location) => imageFolder.open(location),
  'images.copy': (locations) =>
    imageFolder.copy(locations, (progress) => tellOperator('images.progress', progress)),
  'images.undo': (copy) => imageFolder.undo(copy),
  'images.removeOriginals': (copy) => imageFolder.removeOriginals(copy),
  'images.list': () => imageFolder.images(),
  'images.add': (id) => (pickedFiles.has(id) ? imageFolder.add(pickedFiles.get(id)) : null),
  'images.delete': (name) => imageFolder.delete(name),
  'images.append': (part) => imageFolder.append(part),
  'images.pick': () => pickFiles(imageFilter),
  'files.pick': () => pickFiles(serviceFilter),
  'songs.pick': () => pickFiles(songFilter, { button: 'Abrir', isSingle: true }),
  'videos.canConvert': (name) => videoConverter.canConvert(name),
  'videos.convert': (names) => videoConverter.convert(names),
  'videos.cancel': () => videoConverter.cancel(),
  'window.appearance': (appearance) => {
    nativeTheme.themeSource = appearance;
  },
  'window.hasScreenReader': () => app.accessibilitySupportEnabled,
};

ipcMain.handle('request', async (event, name, argument) => {
  if (event.sender !== operatorWindow?.webContents || !Object.hasOwn(requests, name)) {
    throw new Error(`Unknown request: ${name}`);
  }
  const result = await requests[name](JSON.parse(argument));
  return JSON.stringify(result ?? null);
});

ipcMain.on('message', (event, name, argument) => {
  if (event.sender !== operatorWindow?.webContents) {
    outputs.receive(event.sender, name);
  } else if (name === 'closeAnswer') {
    clearTimeout(closeTimer);
    if (JSON.parse(argument)) closeApp();
  } else if (name === 'closeAsked') {
    clearTimeout(closeTimer);
  }
});

function closeApp() {
  canClose = true;
  app.quit();
}

function askToClose(event) {
  if (canClose) return;
  event.preventDefault();
  clearTimeout(closeTimer);
  closeTimer = setTimeout(closeApp, closeAnswerTime);
  tellOperator('confirmClose');
}

function openOperator() {
  operatorWindow = createWindow('operator', {
    title: 'FCI Presenter',
    width: 1280,
    height: 800,
  });
  operatorWindow.once('ready-to-show', () => operatorWindow.show());
  operatorWindow.on('close', askToClose);
  operatorWindow.on('closed', () => {
    operatorWindow = null;
    outputs.dispose();
    app.quit();
  });
  operatorWindow.webContents.on('render-process-gone', () => {
    clearTimeout(closeTimer);
    operatorWindow?.webContents.reload();
  });
}

function blockNetwork() {
  const filter = { urls: ['http://*/*', 'https://*/*', 'ws://*/*', 'wss://*/*'] };
  session.defaultSession.webRequest.onBeforeRequest(filter, (details, callback) => {
    console.error(`Conexión bloqueada: ${details.url}`);
    callback({ cancel: true });
  });
  session.defaultSession.setPermissionRequestHandler((_contents, _permission, callback) =>
    callback(false),
  );
}

async function showGraphicsReport() {
  const measured = await Promise.all(
    outputs.windows().map((window) => measureWindow(window.webContents)),
  );
  if (!operatorWindow) return;
  await dialog.showMessageBox(operatorWindow, {
    message: 'Diagnóstico de gráficos',
    detail: describeGraphics({
      features: app.getGPUFeatureStatus(),
      displays: screen.getAllDisplays(),
      outputs: measured,
    }),
    buttons: ['Cerrar'],
  });
}

function setMenu() {
  Menu.setApplicationMenu(
    Menu.buildFromTemplate([
      {
        label: app.name,
        submenu: [
          { role: 'about', label: 'Acerca de FCI Presenter' },
          { type: 'separator' },
          { role: 'hide', label: 'Ocultar FCI Presenter' },
          { role: 'hideOthers', label: 'Ocultar otros' },
          { type: 'separator' },
          { role: 'quit', label: 'Salir de FCI Presenter' },
        ],
      },
      {
        label: 'Edición',
        submenu: [
          { role: 'undo', label: 'Deshacer' },
          { role: 'redo', label: 'Rehacer' },
          { type: 'separator' },
          { role: 'cut', label: 'Cortar' },
          { role: 'copy', label: 'Copiar' },
          { role: 'paste', label: 'Pegar' },
          { role: 'selectAll', label: 'Seleccionar todo' },
        ],
      },
      {
        label: 'Ventana',
        submenu: [
          { role: 'minimize', label: 'Minimizar' },
          { type: 'separator' },
          { label: 'Diagnóstico de gráficos', click: showGraphicsReport },
        ],
      },
    ]),
  );
}

function start() {
  database = openDatabase(
    path.join(resources, 'better_sqlite3.node'),
    path.join(dataFolder, 'library.sqlite'),
  );
  outputs = new OutputWindows({ createWindow: createOutputWindow, place: placeWindow });
  protocol.handle(
    'app',
    createFileServer({ webRoot: path.join(resources, 'web'), imageFolder, pickedFiles }),
  );
  blockNetwork();
  setMenu();
  openOperator();
  for (const change of ['display-added', 'display-removed', 'display-metrics-changed']) {
    screen.on(change, displaysChanged);
  }
}

if (app.requestSingleInstanceLock()) {
  app.on('second-instance', () => operatorWindow?.show());
  app.on('window-all-closed', () => app.quit());
  app.on('will-quit', () => {
    videoConverter.stop();
    database?.close();
  });
  app.whenReady().then(start).catch((error) => {
    dialog.showErrorBox('FCI Presenter no pudo abrir', String(error.message));
    app.exit(1);
  });
} else {
  app.quit();
}
