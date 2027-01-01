const fs = require('node:fs');

const [target] = process.argv.slice(2);
const rate = 44100;
const seconds = 2;
const length = rate * seconds;
const peak = 0.75;

const horns = [233, 235, 294, 349];
const harmonics = [1, 2, 3, 4, 5, 6, 7, 8, 9];
const attack = 0.02;
const held = 1.4;
const release = 0.05;
const fade = 0.3;

const echoes = [
  { delay: 1557, gain: 0.8 },
  { delay: 1617, gain: 0.79 },
  { delay: 1491, gain: 0.81 },
  { delay: 1422, gain: 0.8 },
  { delay: 1277, gain: 0.82 },
  { delay: 1356, gain: 0.81 },
];
const diffusers = [556, 441, 225];
const roomLevel = 0.25;

const envelope = (time) =>
  Math.min(1, time / attack) * (time < held ? 1 : Math.exp(-(time - held) / release));

const hornAt = (time) =>
  envelope(time) *
  horns.reduce(
    (total, frequency) =>
      harmonics.reduce(
        (sum, harmonic) =>
          sum +
          (Math.sin(2 * Math.PI * frequency * harmonic * time + harmonic) / harmonic) *
            (harmonic > 5 ? 0.5 : 1),
        total,
      ),
    0,
  );

const echo = (input, { delay, gain }) => {
  const output = new Float64Array(length);
  let damped = 0;
  for (let index = 0; index < length; index++) {
    const past = index >= delay ? output[index - delay] : 0;
    damped = past * 0.65 + damped * 0.35;
    output[index] = input[index] + gain * damped;
  }
  return output;
};

const diffuse = (input, delay) => {
  const output = new Float64Array(length);
  for (let index = 0; index < length; index++) {
    const past = index >= delay ? input[index - delay] + 0.5 * output[index - delay] : 0;
    output[index] = past - 0.5 * input[index];
  }
  return output;
};

const dry = Float64Array.from({ length }, (_, index) => hornAt(index / rate));
const echoed = echoes.map((settings) => echo(dry, settings));
const mixed = dry.map(
  (_, index) => echoed.reduce((sum, output) => sum + output[index], 0) / echoes.length,
);
const room = diffusers.reduce(diffuse, mixed);
const samples = dry.map(
  (sample, index) =>
    (sample * (1 - roomLevel) + room[index] * roomLevel) *
    Math.min(1, (length - index) / (rate * fade)),
);

const loudest = samples.reduce((most, sample) => Math.max(most, Math.abs(sample)), 0);
const data = Buffer.alloc(length * 2);
samples.forEach((sample, index) =>
  data.writeInt16LE(Math.round((sample / loudest) * peak * 32767), index * 2),
);

const header = Buffer.alloc(44);
header.write('RIFF', 0, 'ascii');
header.writeUInt32LE(36 + data.length, 4);
header.write('WAVEfmt ', 8, 'ascii');
header.writeUInt32LE(16, 16);
header.writeUInt16LE(1, 20);
header.writeUInt16LE(1, 22);
header.writeUInt32LE(rate, 24);
header.writeUInt32LE(rate * 2, 28);
header.writeUInt16LE(2, 32);
header.writeUInt16LE(16, 34);
header.write('data', 36, 'ascii');
header.writeUInt32LE(data.length, 40);
fs.writeFileSync(target, Buffer.concat([header, data]));
