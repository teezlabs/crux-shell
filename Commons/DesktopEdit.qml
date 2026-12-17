pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Desktop widget edit mode: while active, cards drag, snap to the grid and resize; otherwise they're locked.
Singleton {
  id: root

  property bool active: false

  function toggle(): void {
    root.active = !root.active;
  }

  // A card's saved field ("X", "Y", "Scale", "Card", "Screen"): <key><field> for crux's own cards, an entry in `plugins` for a plugin's.
  function read(key, isPlugin, field, fallback) {
    const store = Settings.data.desktopWidgets;
    const value = isPlugin ? (store.plugins[key] || {})[field.toLowerCase()] : store[key + field];
    return value === undefined ? fallback : value;
  }

  function write(key, isPlugin, field, value) {
    const store = Settings.data.desktopWidgets;
    if (!isPlugin) {
      store[key + field] = value;
      return;
    }
    const all = Object.assign({}, store.plugins);
    all[key] = Object.assign({}, all[key]);
    all[key][field.toLowerCase()] = value;
    store.plugins = all;
  }

  // qs ipc -c crux call desktopWidgets toggleEdit
  IpcHandler {
    target: "desktopWidgets"

    function toggleEdit(): void {
      root.toggle();
    }
    function startEdit(): void {
      root.active = true;
    }
    function stopEdit(): void {
      root.active = false;
    }
  }
}
