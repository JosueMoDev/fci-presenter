const fs = require('node:fs');
const path = require('node:path');

const extensions = ['.jpg', '.jpeg', '.png'];
const finderFile = '.DS_Store';
const comparedPart = 1024 * 1024;
const serviceFile = /^servicio-[0-9a-z-]+\.(pdf|jpg|png|mp4|mov)$/;

const isImage = (name) =>
  !name.startsWith('.') &&
  !serviceFile.test(name) &&
  extensions.includes(path.extname(name).toLowerCase());

const isDirectory = (target) =>
  fs.statSync(target, { throwIfNoEntry: false })?.isDirectory() ?? false;

const isFile = (target) =>
  fs.statSync(target, { throwIfNoEntry: false })?.isFile() ?? false;

const isTaken = (target) =>
  fs.lstatSync(target, { throwIfNoEntry: false }) !== undefined;

function imagesIn(folder) {
  return fs
    .readdirSync(folder)
    .filter((name) => isImage(name) && isFile(path.join(folder, name)))
    .sort((one, other) => {
      const [first, second] = [one.toLowerCase(), other.toLowerCase()];
      return first < second ? -1 : Number(first > second);
    });
}

const entriesIn = (folder) => fs.readdirSync(folder, { withFileTypes: true });

const copyableIn = (entries) =>
  entries.filter((entry) => entry.isFile() && entry.name !== finderFile);

function realPathOf(folder) {
  try {
    return fs.realpathSync(folder);
  } catch {
    return folder;
  }
}

async function hasSameContent(one, other) {
  const [first, second] = await Promise.all([fs.promises.open(one), fs.promises.open(other)]);
  try {
    const parts = [Buffer.alloc(comparedPart), Buffer.alloc(comparedPart)];
    for (;;) {
      const [read, readOther] = await Promise.all([
        first.read(parts[0], 0, comparedPart),
        second.read(parts[1], 0, comparedPart),
      ]);
      const size = read.bytesRead;
      if (size !== readOther.bytesRead) return false;
      if (size === 0) return true;
      if (!parts[0].subarray(0, size).equals(parts[1].subarray(0, size))) return false;
    }
  } finally {
    await Promise.all([first.close(), second.close()]);
  }
}

async function copyWithoutReplacing(source, folder, onCreated) {
  const { name: base, ext: extension, base: name } = path.parse(source);
  for (let number = 1; ; number += 1) {
    const candidate = number === 1 ? name : `${base} (${number})${extension}`;
    const target = path.join(folder, candidate);
    if (isTaken(target)) {
      if (isFile(target) && (await hasSameContent(source, target))) return candidate;
      continue;
    }
    fs.closeSync(fs.openSync(target, 'wx'));
    onCreated(target);
    await fs.promises.copyFile(source, target);
    if (!(await hasSameContent(source, target))) throw new Error('The copy is different');
    return candidate;
  }
}

function createFolders(folder, onCreated = () => {}) {
  for (const directory of [path.dirname(folder), folder]) {
    if (isDirectory(directory)) continue;
    fs.mkdirSync(directory);
    onCreated(directory);
  }
}

function discard(files, folders) {
  for (const file of files) {
    try {
      fs.unlinkSync(file);
    } catch {
      continue;
    }
  }
  for (const folder of [...folders].reverse()) {
    try {
      fs.rmdirSync(folder);
    } catch {
      continue;
    }
  }
}

class ImageFolder {
  #folder = null;

  inspect({ path: base, folder }) {
    try {
      const exists = isDirectory(folder);
      if (!exists && !isDirectory(base)) return { path: folder };
      return {
        path: folder,
        imageCount: exists ? imagesIn(folder).length : 0,
        fileCount: exists ? copyableIn(entriesIn(folder)).length : 0,
      };
    } catch {
      return { path: folder };
    }
  }

  open(location) {
    this.#folder = null;
    try {
      createFolders(location.folder);
      this.#folder = location.folder;
      return this.inspect(location);
    } catch {
      return { path: location.folder };
    }
  }

  async copy({ from, to }, onProgress) {
    const created = [];
    const createdFolders = [];
    try {
      createFolders(to.folder, (folder) => createdFolders.push(folder));
      const hasSource = isDirectory(from.folder);
      const oldPath = realPathOf(from.folder);
      const newPath = realPathOf(to.folder);
      if (newPath.startsWith(`${oldPath}/`)) throw new Error('The new folder is inside');
      const isSame = hasSource && oldPath === newPath;
      const entries = isSame || !hasSource ? [] : entriesIn(from.folder);
      const files = copyableIn(entries);
      const newNames = {};
      for (const [index, { name }] of files.entries()) {
        newNames[name] = await copyWithoutReplacing(
          path.join(from.folder, name),
          to.folder,
          (file) => created.push(file),
        );
        onProgress((index + 1) / files.length);
      }
      const isRemovable = (folder) =>
        hasSource && !isSame && folder.startsWith(`${from.path}/`);
      return {
        from: from.folder,
        to: to.folder,
        newNames,
        created,
        createdFolders,
        removableFolders: [from.folder, path.dirname(from.folder)].filter(isRemovable),
        hasSubfolders: entries.some((entry) => !entry.isFile()),
      };
    } catch {
      discard(created, createdFolders);
      return null;
    }
  }

  undo({ created, createdFolders }) {
    discard(created, createdFolders);
    return null;
  }

  async removeOriginals({ from, to, newNames, removableFolders, hasSubfolders }) {
    if (hasSubfolders) return false;
    try {
      const originals = Object.keys(newNames);
      for (const name of originals) {
        const [original, copied] = [path.join(from, name), path.join(to, newNames[name])];
        if (!(await hasSameContent(original, copied))) return false;
      }
      for (const name of originals) fs.unlinkSync(path.join(from, name));
      for (const folder of removableFolders) {
        const hidden = path.join(folder, finderFile);
        if (isFile(hidden)) fs.unlinkSync(hidden);
        fs.rmdirSync(folder);
      }
      return true;
    } catch {
      return false;
    }
  }

  images() {
    if (this.#folder === null) return null;
    try {
      return imagesIn(this.#folder);
    } catch {
      return null;
    }
  }

  fileNamed(name) {
    const isInside = path.basename(name) === name && (isImage(name) || serviceFile.test(name));
    return this.#folder === null || !isInside ? null : path.join(this.#folder, name);
  }

  async add(source) {
    if (this.#folder === null || !isImage(path.basename(source))) return null;
    const created = [];
    try {
      return await copyWithoutReplacing(source, this.#folder, (file) => created.push(file));
    } catch {
      discard(created, []);
      return null;
    }
  }

  append({ name, data, isFirst }) {
    const file = serviceFile.test(name) ? this.fileNamed(name) : null;
    if (file === null || (!isFirst && !isFile(file)) || (isFirst && isTaken(file))) return false;
    try {
      fs.writeFileSync(file, Buffer.from(data, 'base64'), { flag: isFirst ? 'wx' : 'a' });
      return true;
    } catch {
      discard([file], []);
      return false;
    }
  }

  delete(name) {
    const file = this.fileNamed(name);
    if (file === null) return false;
    try {
      fs.unlinkSync(file);
      return true;
    } catch {
      return false;
    }
  }
}

module.exports = { ImageFolder };
