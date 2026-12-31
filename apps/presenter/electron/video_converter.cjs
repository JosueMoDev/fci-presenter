const { execFile } = require('node:child_process');
const { rmSync } = require('node:fs');
const fs = require('node:fs/promises');

const systemTool = '/usr/bin/avconvert';
const preset = 'Preset1920x1080';
const longestWait = 60 * 60 * 1000;
const shortHeader = 8;
const longHeader = 16;

async function isWholeMovie(file) {
  const handle = await fs.open(file);
  try {
    const { size } = await handle.stat();
    const names = [];
    const header = Buffer.alloc(longHeader);
    for (let start = 0; start < size; ) {
      const { bytesRead } = await handle.read(header, 0, longHeader, start);
      if (bytesRead < shortHeader) return false;
      names.push(header.toString('latin1', 4, 8));
      const short = header.readUInt32BE(0);
      const isLong = short === 1 && bytesRead === longHeader;
      const length = isLong ? Number(header.readBigUInt64BE(8)) : short || size - start;
      if (length < (isLong ? longHeader : shortHeader) || start + length > size) return false;
      start += length;
    }
    return names[0] === 'ftyp' && names.includes('moov');
  } finally {
    await handle.close();
  }
}

class VideoConverter {
  #fileNamed;
  #tool;
  #longestWait;
  #running = null;
  #output = null;

  constructor(fileNamed, options = {}) {
    this.#fileNamed = fileNamed;
    this.#tool = options.tool ?? systemTool;
    this.#longestWait = options.longestWait ?? longestWait;
  }

  async canConvert(name) {
    const file = this.#fileNamed(name);
    if (file === null) return false;
    try {
      await fs.access(this.#tool, fs.constants.X_OK);
      return await isWholeMovie(file);
    } catch {
      return false;
    }
  }

  async convert({ name, into }) {
    const [source, output] = [this.#fileNamed(name), this.#fileNamed(into)];
    if (source === null || output === null || source === output || this.#running) return false;
    if (!(await this.#run(source, output))) {
      await fs.rm(output, { force: true });
      return false;
    }
    return true;
  }

  cancel() {
    this.#running?.kill('SIGKILL');
  }

  stop() {
    if (!this.#running) return;
    this.cancel();
    rmSync(this.#output, { force: true });
  }

  async #run(source, output) {
    const values = ['--preset', preset, '--source', source, '--output', output];
    const options = { timeout: this.#longestWait, killSignal: 'SIGKILL' };
    this.#output = output;
    const hasSucceeded = await new Promise((resolve) => {
      this.#running = execFile(this.#tool, values, options, (error) => resolve(!error));
    });
    this.#running = null;
    if (!hasSucceeded) return false;
    const { size } = await fs.stat(output).catch(() => ({ size: 0 }));
    return size > 0;
  }
}

module.exports = { VideoConverter };
