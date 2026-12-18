pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

// Hyprland rules crux needs whatever the user's config says; runtime rules are lost on a config reload, so they're sent again.
Singleton {
  id: root

  // The bar slides itself between edges, and Hyprland's own fade would run on top.
  function apply(): void {
    Quickshell.execDetached(["hyprctl", "eval", 'hl.layer_rule({ name = "crux-bar-motion", match = { namespace = "^(crux-bar|crux-bar-backdrop)$" }, no_anim = true })']);
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      if (event.name === "configreloaded")
        root.apply();
    }
  }
}
