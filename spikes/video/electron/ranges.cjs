const fs = require('node:fs');
const path = require('node:path');
const { Readable } = require('node:stream');

const types = { '.mp4': 'video/mp4', '.m4v': 'video/mp4', '.mov': 'video/mp4' };

function rangeOf(header, size) {
  const match = /^bytes=(\d*)-(\d*)$/.exec(header ?? '');
  if (!match || (!match[1] && !match[2])) return null;
  const start = match[1] ? Number(match[1]) : Math.max(size - Number(match[2]), 0);
  const end = match[1] && match[2] ? Math.min(Number(match[2]), size - 1) : size - 1;
  return { start, end };
}

async function serveVideo(file, header) {
  const { size } = await fs.promises.stat(file);
  const range = rangeOf(header, size);
  if (range && (range.start >= size || range.start > range.end)) {
    return new Response(null, { status: 416, headers: { 'content-range': `bytes */${size}` } });
  }
  const { start, end } = range ?? { start: 0, end: size - 1 };
  const stream = fs.createReadStream(file, { start, end });
  stream.on('error', () => {});
  return new Response(Readable.toWeb(stream), {
    status: range ? 206 : 200,
    headers: {
      'content-type': types[path.extname(file).toLowerCase()] ?? 'application/octet-stream',
      'content-length': String(end - start + 1),
      'accept-ranges': 'bytes',
      ...(range && { 'content-range': `bytes ${start}-${end}/${size}` }),
    },
  });
}

module.exports = { rangeOf, serveVideo };
