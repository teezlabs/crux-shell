pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// SSH targets for the launcher: the Host entries in ~/.ssh/config.
Singleton {
  id: root

  // [{name, address}] in config order; address is the HostName, or the name when there is none.
  readonly property var hosts: {
    const out = [];
    const seen = {};
    let current = [];
    const lines = (configFile.text() || "").split("\n");
    for (const raw of lines) {
      const line = raw.trim();
      if (line === "" || line.startsWith("#"))
        continue;
      const m = line.match(/^(\S+)\s*=?\s*(.*)$/);
      if (!m)
        continue;
      const key = m[1].toLowerCase();
      if (key === "host" || key === "match") {
        current = [];
        if (key === "match")
          continue;
        for (const name of m[2].split(/\s+/)) {
          if (name === "" || /[*?!]/.test(name) || seen[name])
            continue;
          const h = {
            "name": name,
            "address": name
          };
          seen[name] = true;
          out.push(h);
          current.push(h);
        }
      } else if (key === "hostname") {
        for (const h of current)
          h.address = m[2];
      }
    }
    return out;
  }

  FileView {
    id: configFile
    path: Quickshell.env("HOME") + "/.ssh/config"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
  }
}
