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
    spacing: 20

  SettingsSection {
    title: "Bluetooth"
    description: "Device pairing/connecting/forgetting is in the BLUETOOTH popup — this is the one adapter setting nothing else exposes."

    SettingRow {
      label: "Discoverable"
      enabled: !!root.btAdapter
      NToggle {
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
      NToggle {
        checked: Settings.data.bluetooth.hideUnnamedDevices
        onToggled: checked => Settings.data.bluetooth.hideUnnamedDevices = checked
      }
      NText {
        text: "Off shows devices still using a raw address/UUID as their name (useful mid-pairing)"
        color: Colors.labelText
        size: NText.Size.Caption
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }
  }
  }
}
