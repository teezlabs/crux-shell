pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

// Release notes from Assets/whats-new.json, newest first. An entry counts once a release gives it a version; the newest such is offered once.
Singleton {
  id: root

  readonly property var entries: {
    try {
      return JSON.parse(notes.text());
    } catch (e) {
      console.warn("WhatsNew: couldn't read whats-new.json:", e);
      return [];
    }
  }
  readonly property var latest: root.entries.find(e => !!e.version) || null
  // Seen means that entry or a newer one; an id that's no longer listed counts as old.
  readonly property bool unseen: {
    if (!Settings.isLoaded || Settings.freshInstall || root.latest === null)
      return false;
    const at = root.entries.findIndex(e => e.id === Settings.data.general.whatsNewSeen);
    return at === -1 || at > root.entries.indexOf(root.latest);
  }
  // One window takes the offer; the other monitors' windows then leave it.
  property bool offered: false

  function markSeen(): void {
    if (root.latest)
      Settings.data.general.whatsNewSeen = root.latest.id;
  }

  // Nothing is new to someone who just installed crux.
  function _settle(): void {
    if (Settings.freshInstall)
      root.markSeen();
  }
  Component.onCompleted: if (Settings.isLoaded)
    root._settle()
  Connections {
    target: Settings
    function onSettingsLoaded() {
      root._settle();
    }
  }

  FileView {
    id: notes
    path: Quickshell.shellDir + "/Assets/whats-new.json"
    blockLoading: true
  }
}
