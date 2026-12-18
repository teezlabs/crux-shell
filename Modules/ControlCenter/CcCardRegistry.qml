pragma Singleton

import QtQuick
import qs.Commons

// The Control Center's cards, and the order and visibility the user gave them.
QtObject {
  id: root

  readonly property var ids: ["profile", "tiles", "audio", "media", "weather", "homelab", "plugins", "notifications"]

  readonly property var labels: ({
      "profile": "Profile and shortcuts",
      "tiles": "Toggle tiles",
      "audio": "Sound and brightness",
      "media": "Now playing",
      "weather": "Weather and system stats",
      "homelab": "Homelab",
      "plugins": "Plugin cards",
      "notifications": "Notifications"
    })

  readonly property var symbols: ({
      "profile": "person",
      "tiles": "wifi",
      "audio": "volume_up",
      "media": "music_note",
      "weather": "partly_cloudy_day",
      "homelab": "dns",
      "plugins": "more_horiz",
      "notifications": "notifications"
    })

  // The saved order, then any card added since it was saved.
  readonly property var order: {
    const saved = Array.from(Settings.data.controlCenter.cardOrder).filter(id => root.ids.indexOf(id) !== -1);
    return saved.concat(root.ids.filter(id => saved.indexOf(id) === -1));
  }
  readonly property var hidden: Settings.data.controlCenter.hiddenCards

  // The profile card holds the settings and power buttons, so it always shows.
  function canHide(id: string): bool {
    return id !== "profile";
  }
}
