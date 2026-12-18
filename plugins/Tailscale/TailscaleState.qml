pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Tailscale through its CLI, sampled only while something watches: the Control Center, or the settings page.
Singleton {
  id: root

  // Set by Services/Vpn.qml while the VPN button is on screen.
  property bool watched: false
  // The settings page, which also wants the preferences.
  property int watchers: 0

  property bool available: false
  property bool active: false
  property bool needsLogin: false
  readonly property bool busy: toggleProc.running
  property string lastError: ""

  property string name: ""
  property string address: ""
  // [{name, address, os, online, lastSeen}], online first.
  property var devices: []
  readonly property int onlineCount: root.devices.filter(d => d.online).length

  // From `tailscale debug prefs`; the switches stay hidden when it can't be read.
  property bool prefsKnown: false
  property bool acceptDns: false
  property bool acceptRoutes: false
  property bool shieldsUp: false

  function refresh(): void {
    if (!statusProc.running)
      statusProc.running = true;
    if (root.watchers > 0 && !prefsProc.running && !setProc.running)
      prefsProc.running = true;
  }

  // Needs `tailscale set --operator=$USER` once; without it the CLI refuses and the state stays as it was.
  function toggle(): void {
    if (root.busy || !root.available)
      return;
    root.lastError = "";
    toggleProc.command = ["tailscale", root.active ? "down" : "up"];
    toggleProc.running = true;
  }

  // One `tailscale set` switch, e.g. ("accept-dns", true).
  function setPref(flag: string, on: bool): void {
    if (setProc.running)
      return;
    root.lastError = "";
    setProc.command = ["tailscale", "set", "--" + flag + "=" + on];
    setProc.running = true;
  }

  // The tailnet name: hostnames can be "localhost" (phones) or a cloud instance id.
  function _name(node): string {
    return (node.DNSName || "").split(".")[0] || node.HostName || "";
  }

  function _fail(text: string): void {
    root.lastError = text.trim().split("\n")[0] || "Tailscale didn't accept that.";
  }

  Timer {
    interval: 5000
    running: root.watched || root.watchers > 0
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }
  // Opening the page while the timer already runs for the button.
  onWatchersChanged: if (root.watchers > 0)
    root.refresh()

  Process {
    id: statusProc
    command: ["tailscale", "status", "--json"]
    stdout: StdioCollector {
      id: statusOut
      waitForEnd: true
    }
    onExited: exitCode => {
      try {
        const d = JSON.parse(statusOut.text);
        root.available = true;
        root.active = d.BackendState === "Running";
        root.needsLogin = d.BackendState === "NeedsLogin";
        root.name = root._name(d.Self || {});
        root.address = ((d.Self || {}).TailscaleIPs || [])[0] || "";
        const next = Object.values(d.Peer || {}).map(p => ({
                                                             "name": root._name(p),
                                                             "address": (p.TailscaleIPs || [])[0] || "",
                                                             "os": p.OS || "",
                                                             "online": !!p.Online,
                                                             // Year 1 means never or unknown.
                                                             "lastSeen": p.Online || !p.LastSeen || p.LastSeen.startsWith("0001") ? 0 : Date.parse(p.LastSeen)
                                                           }));
        next.sort((a, b) => a.online !== b.online ? (a.online ? -1 : 1) : a.name.localeCompare(b.name));
        // Only a real change, or the list would rebuild under the pointer every few seconds.
        if (JSON.stringify(next) !== JSON.stringify(root.devices))
          root.devices = next;
      } catch (e) {
        root.available = false;
        root.active = false;
        root.devices = [];
      }
    }
  }

  Process {
    id: prefsProc
    command: ["tailscale", "debug", "prefs"]
    stdout: StdioCollector {
      id: prefsOut
      waitForEnd: true
    }
    onExited: exitCode => {
      try {
        const p = JSON.parse(prefsOut.text);
        root.acceptDns = !!p.CorpDNS;
        root.acceptRoutes = !!p.RouteAll;
        root.shieldsUp = !!p.ShieldsUp;
        root.prefsKnown = true;
      } catch (e) {
        root.prefsKnown = false;
      }
    }
  }

  Process {
    id: toggleProc
    stderr: StdioCollector {
      id: toggleErr
      waitForEnd: true
    }
    onExited: exitCode => {
      if (exitCode !== 0)
        root._fail(toggleErr.text);
      root.refresh();
    }
  }

  Process {
    id: setProc
    stderr: StdioCollector {
      id: setErr
      waitForEnd: true
    }
    onExited: exitCode => {
      if (exitCode !== 0)
        root._fail(setErr.text);
      root.refresh();
    }
  }
}
