import QtQuick
import QtQuick.Layouts
import qs.Widgets

// Bar tab: Layout, Appearance, Monitors and Widgets subtabs.
ColumnLayout {
  id: root
  property string screenName: ""
  spacing: 14

  property string subTab: "layout"

  property string initialSubTab: ""
  onInitialSubTabChanged: if (initialSubTab !== "")
                             root.subTab = initialSubTab

  NTabBar {
    Layout.fillWidth: true
    model: [
      {
        "id": "layout",
        "label": "Layout"
      },
      {
        "id": "appearance",
        "label": "Appearance"
      },
      {
        "id": "monitors",
        "label": "Monitors"
      },
      {
        "id": "widgets",
        "label": "Widgets"
      }
    ]
    activeId: root.subTab
    onActivated: id => root.subTab = id
  }

  BarLayoutSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "layout"
  }

  BarAppearanceSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "appearance"
  }

  BarMonitorsSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "monitors"
  }

  BarWidgetsSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "widgets"
    screenName: root.screenName
  }
}
