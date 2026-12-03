import QtQuick
import QtQuick.Layouts
import qs.Widgets

// Control Center tab: Tiles, Shortcuts and Cards subtabs.
ColumnLayout {
  id: root
  spacing: 14

  property string subTab: "tiles"

  property string initialSubTab: ""
  onInitialSubTabChanged: if (initialSubTab !== "")
                             root.subTab = initialSubTab

  NTabBar {
    Layout.fillWidth: true
    model: [
      {
        "id": "tiles",
        "label": "Tiles"
      },
      {
        "id": "shortcuts",
        "label": "Shortcuts"
      },
      {
        "id": "cards",
        "label": "Cards"
      }
    ]
    activeId: root.subTab
    onActivated: id => root.subTab = id
  }

  ControlCenterTilesSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "tiles"
  }

  ControlCenterShortcutsSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "shortcuts"
  }

  ControlCenterCardsSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "cards"
  }
}
