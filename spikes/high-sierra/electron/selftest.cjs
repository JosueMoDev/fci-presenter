const { app, ipcMain } = require('electron');
const fs = require('node:fs/promises');
const path = require('node:path');

const wait = (milliseconds) => new Promise((resolve) => setTimeout(resolve, milliseconds));

function waitForReport(type, milliseconds) {
  return new Promise((resolve, reject) => {
    const timer = setTimeout(() => {
      ipcMain.off('message', onMessage);
      reject(new Error(`Sin respuesta: ${type}`));
    }, milliseconds);
    function onMessage(_event, text) {
      const message = JSON.parse(text);
      if (message.type !== type) return;
      clearTimeout(timer);
      ipcMain.off('message', onMessage);
      resolve(message);
    }
    ipcMain.on('message', onMessage);
  });
}

async function capture(window, name) {
  const image = await window.webContents.capturePage();
  await fs.writeFile(path.join(process.env.SPIKE_SELFTEST, name), image.toPNG());
}

async function runSelfTest(context) {
  let exitCode = 0;
  try {
    const ready = waitForReport('ready', 20000);
    await wait(3000);
    const output = context.openOutput(context.describeDisplays()[0].id);
    console.log('ready', JSON.stringify(await ready));
    const send = (message) => output.webContents.send('message', JSON.stringify(message));
    const latencies = [];
    for (let index = 0; index < 10; index += 1) {
      const shown = waitForReport('shown', 5000);
      send({ type: 'line', text: `Línea de prueba ${index}: corazón, niño, ¿quién?`, sentAt: Date.now() });
      latencies.push((await shown).latency);
      await wait(300);
    }
    console.log('latencies', JSON.stringify(latencies));
    await capture(output, 'output.png');
    const measured = waitForReport('measured', 20000);
    send({ type: 'measure' });
    console.log('measured', JSON.stringify(await measured));
    await capture(context.operatorWindow, 'operator.png');
    console.log('environment', JSON.stringify(context.describeEnvironment()));
    console.log('blocked', JSON.stringify(context.blockedRequests));
  } catch (error) {
    console.error('SELFTEST FALLÓ', error);
    exitCode = 1;
  }
  app.exit(exitCode);
}

module.exports = { runSelfTest };
