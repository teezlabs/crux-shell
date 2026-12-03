import QtQuick
import Quickshell
import qs.Commons
import qs.Widgets

// Picks the monitor a card lives on; moving it resets its position there.
NSegmented {
  id: picker
  required property string key
  model: Quickshell.screens.map(s => ({
        "key": s.name,
        "label": s.name
      }))
  currentKey: Settings.data.desktopWidgets[picker.key + "Screen"] || (Quickshell.screens.length > 0 ? Quickshell.screens[0].name : "")
  uppercase: false
  onSelected: name => {
    Settings.data.desktopWidgets[picker.key + "Screen"] = name;
    Settings.data.desktopWidgets[picker.key + "X"] = -1;
    Settings.data.desktopWidgets[picker.key + "Y"] = -1;
  }
}
