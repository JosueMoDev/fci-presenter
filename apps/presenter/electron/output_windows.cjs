class OutputWindows {
  #outputs = new Map();
  #spare = null;
  #createWindow;
  #place;

  constructor({ createWindow, place }) {
    this.#createWindow = createWindow;
    this.#place = place;
  }

  prepare() {
    this.#spare ??= this.#create();
  }

  async open(id, content) {
    this.close(id);
    const output = this.#spare ?? this.#create();
    this.#spare = null;
    output.id = id;
    output.content = content;
    this.#outputs.set(id, output);
    this.#place(output.window, id);
    this.#send(output);
    await output.painted;
    if (this.#outputs.get(id) !== output) return false;
    output.window.setOpacity(1);
    this.prepare();
    return true;
  }

  update(id, content) {
    const output = this.#outputs.get(id);
    if (!output) return;
    output.content = content;
    this.#send(output);
  }

  close(id) {
    const output = this.#outputs.get(id);
    this.#outputs.delete(id);
    output?.window.destroy();
  }

  windows() {
    return [...this.#outputs.values()].map(({ window }) => window);
  }

  closeAll() {
    for (const id of [...this.#outputs.keys()]) this.close(id);
  }

  dispose() {
    this.closeAll();
    this.#spare?.window.destroy();
    this.#spare = null;
  }

  placeAll() {
    for (const { window, id } of this.#outputs.values()) this.#place(window, id);
  }

  receive(sender, type) {
    const output = [this.#spare, ...this.#outputs.values()].find(
      (candidate) => candidate?.window.webContents === sender,
    );
    if (!output) return;
    if (type === 'ready') {
      output.isReady = true;
      this.#send(output);
    }
    if (type === 'painted') output.markPainted();
  }

  #create() {
    const window = this.#createWindow();
    const output = { window, id: null, content: null, isReady: false };
    output.painted = new Promise((resolve) => {
      output.markPainted = resolve;
    });
    window.webContents.on('render-process-gone', () => {
      output.isReady = false;
      if (!window.isDestroyed()) window.webContents.reload();
    });
    window.on('closed', () => {
      output.markPainted();
      if (this.#outputs.get(output.id) === output) this.#outputs.delete(output.id);
      if (this.#spare === output) this.#spare = null;
    });
    return output;
  }

  #send({ window, content, isReady }) {
    if (isReady && content !== null && !window.isDestroyed()) {
      window.webContents.send('message', 'content', content);
    }
  }
}

module.exports = { OutputWindows };
