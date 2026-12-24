pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Finds files and folders in the home folder by name, for the launcher. Hidden ones are skipped.
Singleton {
  id: root

  // Absolute paths, nearest to home first.
  property var paths: []
  readonly property bool searching: settle.running || finder.running
  property string _wanted: ""
  property string _searched: ""

  function search(query: string): void {
    root._wanted = query;
    if (query === "") {
      root.paths = [];
      root._searched = "";
    }
    settle.restart();
  }

  function _run(): void {
    if (finder.running || root._wanted === root._searched)
      return;
    root._searched = root._wanted;
    if (root._wanted === "")
      return;
    const pattern = "*" + root._wanted.replace(/[\\*?\[\]]/g, "\\$&").replace(/\s+/g, "*") + "*";
    finder.command = ["sh", "-c", "find \"$HOME\" -mindepth 1 \\( -name '.*' -o -name node_modules \\) -prune -o -iname \"$1\" -print 2>/dev/null | head -n 300", "sh", pattern];
    finder.running = true;
  }

  Timer {
    id: settle
    interval: 150
    onTriggered: root._run()
  }

  Process {
    id: finder
    // Typing went on while this ran, so search again.
    onExited: root._run()
    stdout: StdioCollector {
      onStreamFinished: {
        if (root._wanted === "" || root._searched !== root._wanted)
          return;
        const depth = p => p.split("/").length;
        root.paths = text.split("\n").filter(p => p !== "").sort((a, b) => depth(a) - depth(b) || a.localeCompare(b));
      }
    }
  }
}
