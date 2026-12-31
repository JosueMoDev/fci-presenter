const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('spikeBridge', {
  request: (name, argument) => ipcRenderer.invoke('request', name, argument),
  send: (message) => ipcRenderer.send('message', message),
  listen: (callback) =>
    ipcRenderer.on('message', (_event, message) => callback(message)),
});
