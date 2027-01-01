const fs = require('node:fs');
const path = require('node:path');

const types = { 128: 'ic07', 256: 'ic08', 512: 'ic09', 1024: 'ic10', 32: 'ic11', 64: 'ic12' };
const [source, target] = process.argv.slice(2);

const chunk = (type, data) => {
  const header = Buffer.alloc(8);
  header.write(type, 'ascii');
  header.writeUInt32BE(data.length + 8, 4);
  return Buffer.concat([header, data]);
};

const images = Object.entries(types).map(([size, type]) =>
  chunk(type, fs.readFileSync(path.join(source, `app_icon_${size}.png`))),
);
fs.writeFileSync(target, chunk('icns', Buffer.concat(images)));
