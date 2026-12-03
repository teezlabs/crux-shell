import QtQuick
import QtQuick.Layouts
import qs.Widgets
import qs.Services

// Idle tab: Behavior and Custom subtabs.
ColumnLayout {
  id: root
  spacing: 14

  property string subTab: "behavior"

  property string initialSubTab: ""
  onInitialSubTabChanged: if (initialSubTab !== "")
                             root.subTab = initialSubTab

  NTabBar {
    Layout.fillWidth: true
    model: [
      {
        "id": "behavior",
        "label": "Behavior"
      },
      {
        "id": "custom",
        "label": "Custom"
      }
    ]
    activeId: root.subTab
    onActivated: id => root.subTab = id
  }

  IdleBehaviorSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "behavior"
  }

  IdleCustomSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "custom"
  }
}
