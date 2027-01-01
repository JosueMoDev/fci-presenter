const assert = require('node:assert/strict');
const { test } = require('node:test');
const { describeGraphics, measureWindow } = require('../graphics_report.cjs');

const features = { gpu_compositing: 'enabled', webgl: 'disabled_software', webgl2: 'enabled' };
const displays = [{ size: { width: 1920, height: 1080 }, scaleFactor: 1, displayFrequency: 60 }];

test('el diagnóstico dice los gráficos, las pantallas y la fluidez', () => {
  const output = { renderer: 'AMD', framesPerSecond: 24, longestFrame: 90, width: 1920, height: 1080 };
  const report = describeGraphics({ features, displays, outputs: [output, null] });
  assert.match(report, /WebGL: disabled_software/);
  assert.match(report, /Pantalla 1: 1920 × 1080, escala 1, 60 Hz/);
  assert.match(report, /Salida 1: 24 cuadros por segundo, el más lento 90 ms, 1920 × 1080, AMD/);
  assert.match(report, /Salida 2: no respondió/);
});

test('el diagnóstico avisa si nada se proyecta', () => {
  assert.match(describeGraphics({ features, displays, outputs: [] }), /Ninguna pantalla/);
});

test('una salida que falla no detiene el diagnóstico', async () => {
  const failing = { executeJavaScript: () => Promise.reject(new Error('cerrada')) };
  assert.equal(await measureWindow(failing), null);
});
