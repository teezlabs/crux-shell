import QtQuick
import QtQuick.Layouts
import qs.Widgets

// Connections tab: Wi-Fi, Bluetooth and Hue subtabs.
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
        "id": "hue",
        "label": "Hue"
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

  ConnectionsHueSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "hue"
  }
}
