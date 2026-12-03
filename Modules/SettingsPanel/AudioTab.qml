import QtQuick
import QtQuick.Layouts
import qs.Widgets

// Audio tab: Volume, Devices and Media subtabs.
ColumnLayout {
  id: root
  spacing: 14

  property string subTab: "volume"

  property string initialSubTab: ""
  onInitialSubTabChanged: if (initialSubTab !== "")
                             root.subTab = initialSubTab

  NTabBar {
    Layout.fillWidth: true
    model: [
      {
        "id": "volume",
        "label": "Volume"
      },
      {
        "id": "devices",
        "label": "Devices"
      },
      {
        "id": "media",
        "label": "Media"
      }
    ]
    activeId: root.subTab
    onActivated: id => root.subTab = id
  }

  AudioVolumeSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "volume"
  }

  AudioDevicesSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "devices"
  }

  AudioMediaSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "media"
  }
}
