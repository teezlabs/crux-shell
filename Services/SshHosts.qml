pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

// SSH targets for the launcher: Host entries from ~/.ssh/config, then homelab hosts the config doesn't name.
Singleton {
  id: root

  // [{name, address, target}]; target is what ssh gets: the name for config hosts (keeps User/IdentityFile), the address otherwise.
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
            "address": name,
            "target": name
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
    for (const h of Homelab.hosts) {
      if (!seen[h.name]) {
        seen[h.name] = true;
        out.push({
          "name": h.name,
          "address": h.address,
          "target": h.address
        });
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
