import QtQuick
import Quickshell
import qs.Commons
import qs.Widgets

// Picks the monitor a card lives on; moving it resets its position there.
NSegmented {
  id: picker
  required property string key
  property bool isPlugin: false
  model: Quickshell.screens.map(s => ({
        "key": s.name,
        "label": s.name
      }))
  currentKey: DesktopEdit.read(picker.key, picker.isPlugin, "Screen", "") || (Quickshell.screens.length > 0 ? Quickshell.screens[0].name : "")
  uppercase: false
  onSelected: name => {
    DesktopEdit.write(picker.key, picker.isPlugin, "Screen", name);
    DesktopEdit.write(picker.key, picker.isPlugin, "X", -1);
    DesktopEdit.write(picker.key, picker.isPlugin, "Y", -1);
  }
}
