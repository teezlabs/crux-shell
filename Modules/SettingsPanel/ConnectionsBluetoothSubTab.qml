import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs.Commons
import qs.Services
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Bluetooth adapter settings the Bluetooth popup doesn't expose.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  readonly property var btAdapter: Bluetooth.defaultAdapter

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

  SettingsSection {
    description: "Pair and connect devices from the Bluetooth popup on the bar."

    SettingRow {
      label: "Discoverable"
      enabled: !!root.btAdapter
      FlatToggle {
        checked: !!(root.btAdapter && root.btAdapter.discoverable)
        onToggled: checked => {
          if (root.btAdapter)
            root.btAdapter.discoverable = checked;
        }
      }
      NText {
        text: root.btAdapter ? "Other devices can see this machine while on" : "No adapter"
        color: Colors.labelText
        size: NText.Size.Caption
      }
    }

    SettingRow {
      label: "Hide unnamed devices"
      FlatToggle {
        checked: Settings.data.bluetooth.hideUnnamedDevices
        onToggled: checked => Settings.data.bluetooth.hideUnnamedDevices = checked
      }
      NText {
        text: "Turn off if a device you are pairing is missing"
        color: Colors.labelText
        size: NText.Size.Caption
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }
  }
  }
}
