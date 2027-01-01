const { execFile } = require('node:child_process');
const fs = require('node:fs/promises');
const os = require('node:os');
const path = require('node:path');

const tool = '/usr/bin/avconvert';
const longestWait = 5 * 60 * 1000;

const run = (source, output) =>
  new Promise((resolve) => {
    const options = { timeout: longestWait, killSignal: 'SIGKILL' };
    const values = ['--preset', 'Preset1920x1080', '--source', source, '--output', output];
    execFile(tool, values, options, (error, stdout, stderr) =>
      resolve(error ? `${stderr || stdout || error.message}`.trim().split('\n')[0] : null),
    );
  });

async function isMovie(file) {
  const handle = await fs.open(file);
  try {
    const { buffer } = await handle.read(Buffer.alloc(12), 0, 12, 0);
    return buffer.toString('latin1', 4, 8) === 'ftyp';
  } finally {
    await handle.close();
  }
}

async function convert(source) {
  if (!(await isMovie(source))) return { error: 'el contenido no es un video MP4 o MOV' };
  const folder = await fs.mkdtemp(path.join(os.tmpdir(), 'prueba-video-'));
  const file = path.join(folder, 'convertido.mov');
  const error = await run(source, file);
  if (!error) return { file };
  await fs.rm(folder, { recursive: true, force: true });
  return { error };
}

module.exports = { convert };
