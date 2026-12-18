pragma Singleton

import QtQuick
import qs.Commons
import qs.Services

// The Control Center's cards, and the order and visibility the user gave them. A plugin's card is "plugin:<id>".
QtObject {
  id: root

  readonly property var labels: ({
      "profile": "Profile and shortcuts",
      "tiles": "Toggle tiles",
      "audio": "Sound and brightness",
      "media": "Now playing",
      "weather": "Weather and system stats",
      "notifications": "Notifications"
    })

  readonly property var symbols: ({
      "profile": "person",
      "tiles": "wifi",
      "audio": "volume_up",
      "media": "music_note",
      "weather": "partly_cloudy_day",
      "notifications": "notifications"
    })

  readonly property var pluginCards: Plugins.idsFor("controlCenter").map(id => "plugin:" + id)
  readonly property var ids: ["profile", "tiles", "audio", "media", "weather"].concat(root.pluginCards, ["notifications"])

  // The saved order, then any card added since it was saved.
  readonly property var order: {
    const saved = Array.from(Settings.data.controlCenter.cardOrder).filter(id => root.ids.indexOf(id) !== -1);
    return saved.concat(root.ids.filter(id => saved.indexOf(id) === -1));
  }
  // Plugin cards are opt-in and the built-in ones opt-out, hence two lists.
  readonly property var hidden: Settings.data.controlCenter.hiddenCards
  readonly property var pluginsOn: Settings.data.controlCenter.plugins

  // "" for a built-in card.
  function pluginOf(id: string): string {
    return id.startsWith("plugin:") ? id.slice(7) : "";
  }

  function labelFor(id: string): string {
    return root.labels[id] || Plugins.labelFor(root.pluginOf(id));
  }

  function symbolFor(id: string): string {
    const plugin = root.pluginOf(id);
    return plugin === "" ? root.symbols[id] : (Plugins.entries[plugin].symbol || "more_horiz");
  }

  function setOn(id: string, on: bool): void {
    const plugin = root.pluginOf(id);
    if (plugin !== "") {
      if (on)
        Settings.addCcItem("plugins", plugin);
      else
        Settings.removeCcItem("plugins", root.pluginsOn.indexOf(plugin));
      return;
    }
    const rest = Array.from(root.hidden).filter(h => h !== id);
    Settings.data.controlCenter.hiddenCards = on ? rest : rest.concat([id]);
  }

  // The profile card holds the settings and power buttons, so it always shows.
  function canHide(id: string): bool {
    return id !== "profile";
  }
}
