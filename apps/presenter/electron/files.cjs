const fs = require('node:fs/promises');
const path = require('node:path');
const { respondWithVideo } = require('./video_ranges.cjs');

const types = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.png': 'image/png',
  '.pdf': 'application/pdf',
  '.wav': 'audio/wav',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
};

const videos = ['.mp4', '.mov'];

const fontFolders = ['/Library/Fonts', '/System/Library/Fonts/Supplemental'];
const systemFonts = ['Georgia.ttf', 'Georgia Bold.ttf'];

async function respondWith(file) {
  try {
    const type = types[path.extname(file).toLowerCase()] ?? 'application/octet-stream';
    return new Response(await fs.readFile(file), {
      headers: { 'content-type': type, 'cache-control': 'no-store' },
    });
  } catch {
    return new Response(null, { status: 404 });
  }
}

async function respondWithFont(name) {
  if (!systemFonts.includes(name)) return new Response(null, { status: 404 });
  for (const folder of fontFolders) {
    const response = await respondWith(path.join(folder, name));
    if (response.ok) return response;
  }
  return new Response(null, { status: 404 });
}

function createFileServer({ webRoot, imageFolder, pickedFiles }) {
  return async (request) => {
    const requested = decodeURIComponent(new URL(request.url).pathname);
    const [, area, ...rest] = requested.split('/');
    const name = rest.join('/');
    if (area === '__fonts') return respondWithFont(name);
    if (area === '__images' || area === '__picked') {
      const file = area === '__images' ? imageFolder.fileNamed(name) : pickedFiles.get(name);
      if (!file) return new Response(null, { status: 404 });
      return area === '__images' && videos.includes(path.extname(file))
        ? respondWithVideo(file, request.headers.get('range'))
        : respondWith(file);
    }
    const file = path.join(webRoot, requested === '/' ? 'index.html' : requested);
    return file.startsWith(webRoot + path.sep)
      ? respondWith(file)
      : new Response(null, { status: 403 });
  };
}

module.exports = { createFileServer };
