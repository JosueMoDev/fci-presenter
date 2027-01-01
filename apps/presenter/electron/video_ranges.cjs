const fs = require('node:fs');
const { Readable } = require('node:stream');

function rangeOf(header, size) {
  const match = /^bytes=(\d*)-(\d*)$/.exec(header ?? '');
  if (!match || (!match[1] && !match[2])) return null;
  const start = match[1] ? Number(match[1]) : Math.max(size - Number(match[2]), 0);
  const end = match[1] && match[2] ? Math.min(Number(match[2]), size - 1) : size - 1;
  return { start, end };
}

async function respondWithVideo(file, header) {
  let size;
  try {
    ({ size } = await fs.promises.stat(file));
  } catch {
    return new Response(null, { status: 404 });
  }
  const range = rangeOf(header, size);
  if (range && (range.start >= size || range.start > range.end)) {
    return new Response(null, { status: 416, headers: { 'content-range': `bytes */${size}` } });
  }
  const { start, end } = range ?? { start: 0, end: size - 1 };
  const stream = fs.createReadStream(file, size === 0 ? {} : { start, end });
  stream.on('error', () => {});
  return new Response(Readable.toWeb(stream), {
    status: range ? 206 : 200,
    headers: {
      'content-type': 'video/mp4',
      'content-length': String(end - start + 1),
      'accept-ranges': 'bytes',
      'cache-control': 'no-store',
      ...(range && { 'content-range': `bytes ${start}-${end}/${size}` }),
    },
  });
}

module.exports = { rangeOf, respondWithVideo };
