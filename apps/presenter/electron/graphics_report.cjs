const longestMeasure = 5000;

const measureInPage = `new Promise((resolve) => {
  const context = document.createElement('canvas').getContext('webgl');
  const info = context?.getExtension('WEBGL_debug_renderer_info');
  const renderer = info ? context.getParameter(info.UNMASKED_RENDERER_WEBGL) : null;
  context?.getExtension('WEBGL_lose_context')?.loseContext();
  let first = null;
  let previous = null;
  let longest = 0;
  let frames = 0;
  const count = (now) => {
    first ??= now;
    if (previous !== null) {
      frames += 1;
      longest = Math.max(longest, now - previous);
    }
    previous = now;
    if (now - first < 3000) return requestAnimationFrame(count);
    resolve({
      renderer,
      framesPerSecond: Math.round((frames * 1000) / (now - first)),
      longestFrame: Math.round(longest),
      width: Math.round(innerWidth * devicePixelRatio),
      height: Math.round(innerHeight * devicePixelRatio),
    });
  };
  requestAnimationFrame(count);
})`;

async function measureWindow(contents) {
  let timer;
  const expired = new Promise((resolve) => {
    timer = setTimeout(() => resolve(null), longestMeasure);
  });
  try {
    return await Promise.race([contents.executeJavaScript(measureInPage), expired]);
  } catch {
    return null;
  } finally {
    clearTimeout(timer);
  }
}

function describeGraphics({ features, displays, outputs }) {
  const lines = [
    `Composición: ${features.gpu_compositing}`,
    `WebGL: ${features.webgl}`,
    `WebGL 2: ${features.webgl2}`,
    ...displays.map(
      ({ size, scaleFactor, displayFrequency }, index) =>
        `Pantalla ${index + 1}: ${size.width} × ${size.height}, escala ${scaleFactor}, ${displayFrequency} Hz`,
    ),
    ...outputs.map((output, index) =>
      output
        ? `Salida ${index + 1}: ${output.framesPerSecond} cuadros por segundo, el más lento ${output.longestFrame} ms, ${output.width} × ${output.height}, ${output.renderer ?? 'gráficos desconocidos'}`
        : `Salida ${index + 1}: no respondió`,
    ),
  ];
  if (outputs.length === 0) lines.push('Ninguna pantalla está proyectando.');
  return lines.join('\n');
}

module.exports = { describeGraphics, measureWindow };
