import QtQuick
import QtQuick.Layouts
import qs.Widgets

// Network & Devices tab: connections, keyboard and scrolling.
ColumnLayout {
  id: root
  spacing: 14

  property string subTab: "wifi"

  property string initialSubTab: ""
  onInitialSubTabChanged: if (initialSubTab !== "")
                             root.subTab = initialSubTab

  NTabBar {
    Layout.fillWidth: true
    model: [
      {
        "id": "wifi",
        "label": "Wi-Fi"
      },
      {
        "id": "bluetooth",
        "label": "Bluetooth"
      },
      {
        "id": "vpn",
        "label": "VPN"
      },
      {
        "id": "hue",
        "label": "Hue"
      },
      {
        "id": "keyboard",
        "label": "Keyboard & scrolling"
      }
    ]
    activeId: root.subTab
    onActivated: id => root.subTab = id
  }

  ConnectionsWifiSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "wifi"
  }

  ConnectionsBluetoothSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "bluetooth"
  }

  DevicesVpnSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "vpn"
  }

  ConnectionsHueSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "hue"
  }

  DevicesKeyboardSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "keyboard"
  }
}
