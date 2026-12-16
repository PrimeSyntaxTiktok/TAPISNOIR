const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('chaosDesktop', {
  google: lang => ipcRenderer.invoke('google', lang),
  open: url => ipcRenderer.invoke('open', url),
  check: () => ipcRenderer.invoke('check'),
  install: () => ipcRenderer.invoke('install'),
  fullscreen: () => ipcRenderer.invoke('fullscreen'),
  onUpdate: cb => ipcRenderer.on('update', (_e, state) => cb(state)),
});
