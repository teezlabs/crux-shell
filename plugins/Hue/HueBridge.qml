pragma Singleton

import QtQml
import QtQuick
import Quickshell
import qs.Services

// Philips Hue control over the bridge's local HTTP API (v1), ported from noctalia's HueService.
Singleton {
  id: root

  readonly property var conf: Plugins.config("Hue")
  readonly property string bridgeIp: conf.bridgeIp || ""
  readonly property string username: conf.username || ""
  readonly property string selectedGroupId: conf.selectedGroupId || ""
  readonly property bool paired: bridgeIp !== "" && username !== ""

  property bool discovering: false
  property string discoveryError: ""

  property bool pairing: false
  property string pairingError: ""
  property int pairingSecondsLeft: 0

  // Reassigned only when the set of groups changes, never on brightness or power updates, to avoid a binding loop.
  property var groupsData: [] // [{ groupId, name, on, brightness01 }]

  // Persistent Group objects (stable identity) mirroring groupsData, mutated in place
  property var groups: []
  property bool fetchingGroups: false
  property string groupsError: ""

  function getGroup(groupId) {
    for (var i = 0; i < root.groups.length; i++) {
      if (root.groups[i].groupId === groupId)
        return root.groups[i];
    }
    return null;
  }

  readonly property QtObject selectedGroup: root.getGroup(root.selectedGroupId)

  // The colour a group's lights show, from its v1 `action` state, whichever colour mode it's in.
  function actionColor(action) {
    if (!action)
      return Qt.rgba(1, 1, 1, 1);
    if (action.colormode === "xy" && Array.isArray(action.xy))
      return root._xyToRgb(action.xy[0], action.xy[1]);
    if (action.colormode === "ct" && typeof action.ct === "number")
      return root._kelvinToRgb(1000000 / action.ct);
    if (typeof action.hue === "number" && typeof action.sat === "number")
      return Qt.hsva(action.hue / 65535, action.sat / 254, 1, 1);
    return Qt.rgba(1, 1, 1, 1);
  }

  // CIE xy to sRGB at full brightness (Philips' published conversion).
  function _xyToRgb(x, y) {
    const z = 1 - x - y;
    const Y = 1;
    const X = y > 0 ? (Y / y) * x : 0;
    const Z = y > 0 ? (Y / y) * z : 0;
    let r = X * 1.656492 - Y * 0.354851 - Z * 0.255038;
    let g = -X * 0.707196 + Y * 1.655397 + Z * 0.036152;
    let b = X * 0.051713 - Y * 0.121364 + Z * 1.011530;
    const gamma = c => c <= 0.0031308 ? 12.92 * c : 1.055 * Math.pow(c, 1 / 2.4) - 0.055;
    r = gamma(Math.max(0, r));
    g = gamma(Math.max(0, g));
    b = gamma(Math.max(0, b));
    const m = Math.max(r, g, b, 1e-6);
    return Qt.rgba(r / m, g / m, b / m, 1);
  }

  // sRGB to CIE xy (Philips' published conversion); the bridge clips it to what the bulb can show.
  function rgbToXy(c) {
    const lin = v => v > 0.04045 ? Math.pow((v + 0.055) / 1.055, 2.4) : v / 12.92;
    const r = lin(c.r), g = lin(c.g), b = lin(c.b);
    const X = r * 0.664511 + g * 0.154324 + b * 0.162028;
    const Y = r * 0.283881 + g * 0.668433 + b * 0.047685;
    const Z = r * 0.000088 + g * 0.072310 + b * 0.986039;
    const sum = X + Y + Z;
    if (sum <= 0)
      return [0.3227, 0.329];
    return [Math.round(X / sum * 10000) / 10000, Math.round(Y / sum * 10000) / 10000];
  }

  // Colour temperature to RGB (Tanner Helland's fit), for lights in white mode.
  function _kelvinToRgb(k) {
    const t = Math.max(1000, Math.min(40000, k)) / 100;
    const r = t <= 66 ? 255 : 329.698727446 * Math.pow(t - 60, -0.1332047592);
    const g = t <= 66 ? 99.4708025861 * Math.log(t) - 161.1195681661 : 288.1221695283 * Math.pow(t - 60, -0.0755148492);
    const b = t >= 66 ? 255 : (t <= 19 ? 0 : 138.5177312231 * Math.log(t - 10) - 305.0447927307);
    const c = v => Math.max(0, Math.min(255, v)) / 255;
    return Qt.rgba(c(r), c(g), c(b), 1);
  }

  // Re-reads one group's power, brightness and colour in place (the popup calls this when it opens).
  function refreshGroup(group) {
    if (!root.paired || !group)
      return;
    const request = new XMLHttpRequest();
    request.onreadystatechange = function () {
      if (request.readyState !== XMLHttpRequest.DONE || request.status !== 200)
        return;
      try {
        const g = JSON.parse(request.responseText);
        if (!g || !g.action)
          return;
        group.on = !!(g.state && g.state.any_on);
        if (typeof g.action.bri === "number")
          group.brightness01 = g.action.bri / 254;
        group.lightColor = root.actionColor(g.action);
      } catch (e) {
        console.warn("[Hue] Couldn't read group", group.groupId, e);
      }
    };
    request.open("GET", `http://${root.bridgeIp}/api/${root.username}/groups/${group.groupId}`);
    request.send();
  }

  function selectGroup(groupId, groupName) {
    Plugins.save("Hue", {
                   "selectedGroupId": groupId,
                   "selectedGroupName": groupName
                 });
  }

  function forget() {
    pairingTimer.stop();
    Plugins.save("Hue", {
                   "bridgeIp": "",
                   "username": "",
                   "selectedGroupId": "",
                   "selectedGroupName": ""
                 });
    root.groupsData = [];
  }

  // --------------------------------
  // Bridge discovery via Hue's public discovery endpoint
  function discoverBridge() {
    if (root.discovering)
      return;

    root.discovering = true;
    root.discoveryError = "";

    const request = new XMLHttpRequest();
    request.onreadystatechange = function () {
      if (request.readyState !== XMLHttpRequest.DONE)
        return;

      root.discovering = false;

      if (request.status !== 200) {
        root.discoveryError = "Discovery request failed.";
        console.warn("[Hue] Discovery request failed with status:", request.status);
        return;
      }

      try {
        const results = JSON.parse(request.responseText);
        if (Array.isArray(results) && results.length > 0 && results[0].internalipaddress) {
          Plugins.save("Hue", {
            "bridgeIp": results[0].internalipaddress
          });
          console.log("[Hue] Discovered bridge at:", results[0].internalipaddress);
        } else {
          root.discoveryError = "No bridge found on the network.";
        }
      } catch (e) {
        root.discoveryError = "Discovery request failed.";
        console.warn("[Hue] Failed to parse discovery response:", e);
      }
    };

    request.onerror = function () {
      root.discovering = false;
      root.discoveryError = "Discovery request failed.";
    };

    request.open("GET", "https://discovery.meethue.com/");
    request.send();
  }

  // --------------------------------
  // Pairing: POST /api until the bridge's link button is pressed
  Timer {
    id: pairingTimer
    interval: 1000
    repeat: true
    onTriggered: {
      root.pairingSecondsLeft--;
      if (root.pairingSecondsLeft <= 0) {
        pairingTimer.stop();
        root.pairing = false;
        root.pairingError = "Pairing timed out.";
        return;
      }
      root._attemptPair();
    }
  }

  function startPairing(ip) {
    if (root.pairing)
      return;

    if (!ip || ip.trim() === "") {
      root.pairingError = "Enter a bridge IP first.";
      return;
    }

    Plugins.save("Hue", {
      "bridgeIp": ip.trim()
    });
    root.pairing = true;
    root.pairingError = "";
    root.pairingSecondsLeft = 30;
    root._attemptPair();
    pairingTimer.start();
  }

  function cancelPairing() {
    pairingTimer.stop();
    root.pairing = false;
    root.pairingError = "";
  }

  function _attemptPair() {
    const request = new XMLHttpRequest();
    request.onreadystatechange = function () {
      if (request.readyState !== XMLHttpRequest.DONE)
        return;

      if (request.status !== 200) {
        // Bridge unreachable at this IP - stop retrying, surface the error immediately
        pairingTimer.stop();
        root.pairing = false;
        root.pairingError = "Bridge unreachable at that IP.";
        return;
      }

      try {
        const results = JSON.parse(request.responseText);
        const entry = Array.isArray(results) ? results[0] : null;

        if (entry && entry.success && entry.success.username) {
          pairingTimer.stop();
          root.pairing = false;
          root.pairingError = "";
          Plugins.save("Hue", {
            "username": entry.success.username
          });
          console.log("[Hue] Paired with bridge successfully");
          root.fetchGroups();
        } else if (entry && entry.error && entry.error.type === 101) {
          // Link button not pressed yet - keep waiting for the timer to retry
        } else if (entry && entry.error) {
          pairingTimer.stop();
          root.pairing = false;
          root.pairingError = entry.error.description || "Pairing failed.";
        }
      } catch (e) {
        console.warn("[Hue] Failed to parse pairing response:", e);
      }
    };

    request.onerror = function () {
      pairingTimer.stop();
      root.pairing = false;
      root.pairingError = "Bridge unreachable at that IP.";
    };

    request.open("POST", `http://${root.bridgeIp}/api`);
    request.setRequestHeader("Content-Type", "application/json");
    request.send(JSON.stringify({
                                  "devicetype": "crux-shell#" + Quickshell.env("USER")
                                }));
  }

  // --------------------------------
  // Groups (rooms/zones)
  function fetchGroups() {
    if (!root.paired || root.fetchingGroups)
      return;

    root.fetchingGroups = true;
    root.groupsError = "";

    const request = new XMLHttpRequest();
    request.onreadystatechange = function () {
      if (request.readyState !== XMLHttpRequest.DONE)
        return;

      root.fetchingGroups = false;

      if (request.status !== 200) {
        root.groupsError = "Failed to fetch rooms/zones.";
        if (request.status === 0 && retryTimer.attempts++ < 12)
          retryTimer.restart();
        return;
      }

      try {
        const data = JSON.parse(request.responseText);
        if (Array.isArray(data) && data[0] && data[0].error) {
          root.groupsError = data[0].error.description || "Failed to fetch rooms/zones.";
          return;
        }

        const parsed = [];
        for (var groupId in data) {
          const g = data[groupId];
          if (!g || (g.type !== "Room" && g.type !== "Zone"))
            continue;
          const bri = (g.action && typeof g.action.bri === "number") ? g.action.bri : 0;
          parsed.push({
                        "groupId": groupId,
                        "name": g.name,
                        "on": !!(g.action && g.action.on),
                        "brightness01": bri / 254,
                        "lightColor": root.actionColor(g.action)
                      });
        }
        root.groupsData = parsed;

        // Default to the first room/zone if none selected yet
        if (root.selectedGroupId === "" && parsed.length > 0) {
          root.selectGroup(parsed[0].groupId, parsed[0].name);
        }
      } catch (e) {
        root.groupsError = "Failed to fetch rooms/zones.";
        console.warn("[Hue] Failed to parse groups response:", e);
      }
    };

    request.onerror = function () {
      root.fetchingGroups = false;
      root.groupsError = "Failed to fetch rooms/zones.";
    };

    request.open("GET", `http://${root.bridgeIp}/api/${root.username}/groups`);
    request.send();
  }

  // Stable per-group object; updates apply in place rather than rebuilding the list (that looped and hammered the bridge).
  component Group: QtObject {
    id: group

    required property var modelData
    property string groupId: modelData.groupId
    property string name: modelData.name
    property bool on: modelData.on
    property real brightness01: modelData.brightness01
    property color lastColor: "white"
    // What the lights actually show, read from the bridge; updated locally on setColor.
    property color lightColor: modelData.lightColor !== undefined ? modelData.lightColor : "white"

    property real queuedBrightness01: -1

    readonly property Timer debounceTimer: Timer {
      interval: 120
      onTriggered: {
        if (group.queuedBrightness01 >= 0) {
          group._sendBrightness(group.queuedBrightness01);
          group.queuedBrightness01 = -1;
        }
      }
    }

    // Called continuously while the user drags the slider - cheap local update only
    function setBrightness(value01) {
      const clamped = Math.max(0, Math.min(1, value01));
      group.brightness01 = clamped;
      group.on = clamped > 0;
      group.queuedBrightness01 = clamped;
      debounceTimer.restart();
    }

    // Applies an RGB colour as exact CIE xy; hue/sat only approximates it.
    function setColor(rgbColor) {
      const xy = root.rgbToXy(rgbColor);
      group.lastColor = rgbColor;
      group.lightColor = root._xyToRgb(xy[0], xy[1]);
      group.on = true;
      debounceTimer.stop();
      group.queuedBrightness01 = -1;
      group._sendState({
                          "on": true,
                          "xy": xy
                        });
    }

    function setOn(newOn) {
      group.on = newOn;
      debounceTimer.stop();
      group.queuedBrightness01 = -1;
      group._sendState({
                          "on": newOn
                        });
    }

    function _sendBrightness(value01) {
      const bri = Math.max(1, Math.round(value01 * 254));
      group._sendState({
                          "on": true,
                          "bri": bri
                        });
    }

    function _sendState(payload) {
      if (!root.paired)
        return;

      const request = new XMLHttpRequest();
      request.onreadystatechange = function () {
        if (request.readyState !== XMLHttpRequest.DONE)
          return;
        if (request.status !== 200) {
          console.warn("[Hue] Failed to update group", group.groupId, "status:", request.status);
        }
      };
      request.onerror = function () {
        console.warn("[Hue] Network error updating group", group.groupId);
      };
      request.open("PUT", `http://${root.bridgeIp}/api/${root.username}/groups/${group.groupId}/action`);
      request.setRequestHeader("Content-Type", "application/json");
      request.send(JSON.stringify(payload));
    }
  }

  Component {
    id: groupComponent
    Group {}
  }

  // Built in full, then published once. Publishing each group as an Instantiator made it rebuilt the lists showing them
  // in the middle of that, which crashed Qt while pairing with the settings page open (docs/design-notes.md).
  function _rebuildGroups(): void {
    const old = root.groups;
    root.groups = root.groupsData.map(d => groupComponent.createObject(root, {
                                                                        "modelData": d
                                                                      }));
    for (const group of old)
      group.destroy();
  }

  // Settings load async, so paired flips true after startup; network may lag too.
  onPairedChanged: if (paired) fetchGroups()

  Timer {
    id: retryTimer
    interval: 5000
    property int attempts: 0
    onTriggered: root.fetchGroups()
  }

  onGroupsDataChanged: {
    retryTimer.attempts = 0;
    root._rebuildGroups();
  }

  Component.onCompleted: {
    if (root.paired)
      fetchGroups();
  }
}
