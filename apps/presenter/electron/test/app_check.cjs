const { app, BrowserWindow } = require('electron');
const fs = require('node:fs');
const path = require('node:path');

const results = process.env.FCI_RESULTS;
const longestWait = 30000;
const wait = (milliseconds) => new Promise((resolve) => setTimeout(resolve, milliseconds));
const problems = [];
let hasFailed = false;

function expect(description, isMet) {
  hasFailed ||= !isMet;
  console.log(`${isMet ? 'OK   ' : 'FALLO'} ${description}`);
}

const windowFor = (role) =>
  BrowserWindow.getAllWindows().find((window) => window.webContents.getURL().includes(`role=${role}`));

const visibleOutput = () =>
  BrowserWindow.getAllWindows().find(
    (window) => window.webContents.getURL().includes('role=output') && window.getOpacity() === 1,
  );

async function waitFor(find) {
  const start = Date.now();
  while (Date.now() - start < longestWait) {
    const found = await find();
    if (found) return found;
    await wait(100);
  }
  return null;
}

async function capture(window, name) {
  const image = await window.webContents.capturePage();
  fs.writeFileSync(path.join(results, name), image.toPNG());
}

const contentWith = (text) => ({
  projection: {
    mode: 'normal',
    liveFragmentId: '1',
    liveContent: {
      module: 'songs',
      id: 'prueba',
      title: 'Prueba',
      fragments: [{ id: '1', text, citation: null, attribution: null, layout: 'full' }],
      animation: null,
    },
  },
  background: 'purple',
  imageName: null,
  theme: { family: 'serif', thickness: 'bold' },
  textSize: 100,
  imageShade: 100,
});

async function check() {
  const operator = await waitFor(() => windowFor('operator'));
  expect('abre el panel', operator !== null);
  const request = async (name, argument) =>
    JSON.parse(
      await operator.webContents.executeJavaScript(
        `fciShell.request(${JSON.stringify(name)}, ${JSON.stringify(JSON.stringify(argument ?? null))})`,
      ),
    );
  const select = (sql) => request('database.select', { sql, args: [] });

  const version = await waitFor(async () => {
    const { rows } = await select('PRAGMA user_version').catch(() => ({ rows: [[0]] }));
    return rows[0][0];
  });
  expect(`crea la base de datos (esquema ${version})`, version > 0);
  const { rows } = await select("SELECT count(*) FROM sqlite_master WHERE name = 'song_search'");
  expect('crea el índice de búsqueda', rows[0][0] === 1);
  await wait(6000);
  await capture(operator, 'panel.png');

  const [display] = await request('displays.list');
  const opening = Date.now();
  const hasOpened = await request('outputs.open', { id: display.id, content: contentWith('Corazón, niño, ¿quién?') });
  expect(`abre una salida en ${Date.now() - opening} ms`, hasOpened === true);
  const output = visibleOutput();
  expect('la salida queda a la vista', output !== undefined);
  await wait(500);
  await capture(output, 'salida.png');
  expect('el teclado sigue en el panel', !output.isFocused());

  await request('outputs.update', { id: display.id, content: contentWith('Otra línea') });
  await wait(500);
  await capture(output, 'salida_2.png');

  output.webContents.forcefullyCrashRenderer();
  await wait(4000);
  await capture(output, 'salida_recuperada.png');
  await request('outputs.close', display.id);
  expect('cierra la salida', visibleOutput() === undefined);
  expect('el panel sigue abierto', !operator.isDestroyed());
  expect(`sin errores ni conexiones a internet: ${problems.join(' | ')}`, problems.length === 0);
}

app.on('web-contents-created', (_event, contents) => {
  contents.on('console-message', (_message, level, text) => {
    if (level >= 3) problems.push(text);
  });
});
const showError = console.error;
console.error = (...values) => {
  problems.push(values.join(' '));
  showError(...values);
};

require('../main.cjs');

app.whenReady().then(async () => {
  try {
    await check();
  } catch (error) {
    expect(`termina sin errores (${error.stack})`, false);
  }
  console.log(hasFailed ? 'RESULTADO: FALLO' : 'RESULTADO: OK');
  app.exit(hasFailed ? 1 : 0);
});
