pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

// Release notes from Assets/whats-new.json, newest first. The newest entry is offered once, by its id.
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
  readonly property var latest: root.entries.length > 0 ? root.entries[0] : null
  readonly property bool unseen: Settings.isLoaded && !Settings.freshInstall && root.latest !== null && Settings.data.general.whatsNewSeen !== root.latest.id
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
