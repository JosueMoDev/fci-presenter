const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('fciShell', {
  request: (name, argument) => ipcRenderer.invoke('request', name, argument),
  send: (name, argument) => ipcRenderer.send('message', name, argument),
  listen: (callback) =>
    ipcRenderer.on('message', (_event, name, argument) => callback(name, argument)),
});
