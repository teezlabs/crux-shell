pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

// Saves the wallpaper, colors and bar under a name, and puts them back.
Singleton {
  id: root

  readonly property var saved: Settings.data.looks.saved

  // Only these are saved; the rest of each group is personal (API keys, folders) or not about looks.
  readonly property var _keys: ({
      "theme": ColorSchemes.roles.concat(["colorScheme", "darkMode"]),
      "wallpaper": ["path", "screenOverrides", "matugenScheme", "matugenColorIndex"],
      "bar": ["position", "monitors", "screenOverrides", "thickness", "floating", "floatMargin", "showBorder", "borderWidth", "showBackground", "barBackgroundOpacity", "backgroundOpacity", "groupSections", "workspaceStyle", "widgetSpacing", "contentPadding"]
    })
  readonly property var _sections: ["left", "center", "right"]

  function _copy(value: var): var {
    return JSON.parse(JSON.stringify(value));
  }

  function _capture(name: string): var {
    const look = {
      "name": name,
      "widgets": {}
    };
    for (const group in root._keys) {
      look[group] = {};
      for (const key of root._keys[group])
        look[group][key] = root._copy(Settings.data[group][key]);
    }
    for (const s of root._sections)
      look.widgets[s] = root._copy(Settings.data.bar.widgets[s]);
    return look;
  }

  // Saving under a name that exists replaces that look in place.
  function save(name: string): void {
    const n = name.trim();
    if (n === "")
      return;
    const next = root._copy(root.saved);
    const at = next.findIndex(l => l.name === n);
    if (at === -1)
      next.push(root._capture(n));
    else
      next[at] = root._capture(n);
    Settings.data.looks.saved = next;
    Toast.show("Saved " + n);
  }

  function remove(name: string): void {
    Settings.data.looks.saved = root._copy(root.saved).filter(l => l.name !== name);
  }

  function apply(name: string): bool {
    const found = root.saved.find(l => l.name === name);
    if (!found)
      return false;
    const look = root._copy(found);
    for (const group in root._keys) {
      for (const key of root._keys[group]) {
        const value = look[group] ? look[group][key] : undefined;
        // Unchanged values are skipped, so nothing that watches them restarts.
        if (value !== undefined && JSON.stringify(value) !== JSON.stringify(Settings.data[group][key]))
          Settings.data[group][key] = value;
      }
    }
    for (const s of root._sections) {
      const list = look.widgets ? look.widgets[s] : undefined;
      if (list && JSON.stringify(list) !== JSON.stringify(Settings.data.bar.widgets[s]))
        Settings.data.bar.widgets[s] = list;
    }
    // Rewrites the other apps' colors; crux keeps the saved ones. A preset has no wallpaper colors to write.
    if (Settings.data.theme.colorScheme === "" && Settings.data.wallpaper.path !== "")
      Matugen.generateFrom(Settings.data.wallpaper.path, true);
    Toast.show(name + " applied");
    return true;
  }

  IpcHandler {
    target: "looks"
    function list(): string {
      return root.saved.map(l => l.name).join("\n");
    }
    function apply(name: string): string {
      return root.apply(name) ? "ok" : "no look named " + name;
    }
    function save(name: string): void {
      root.save(name);
    }
  }

  // Referenced from shell.qml so the IPC target exists before the settings panel opens.
  function init(): void {
  }
}
