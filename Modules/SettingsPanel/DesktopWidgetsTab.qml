import QtQuick
import QtQuick.Layouts
import qs.Widgets

// Desktop Widgets tab: General, Clock, Music and Weather subtabs.
ColumnLayout {
  id: root
  spacing: 14

  property string subTab: "general"

  property string initialSubTab: ""
  onInitialSubTabChanged: if (initialSubTab !== "")
                             root.subTab = initialSubTab

  NTabBar {
    Layout.fillWidth: true
    model: [
      {
        "id": "general",
        "label": "General"
      },
      {
        "id": "clock",
        "label": "Clock"
      },
      {
        "id": "music",
        "label": "Music"
      },
      {
        "id": "weather",
        "label": "Weather"
      }
    ]
    activeId: root.subTab
    onActivated: id => root.subTab = id
  }

  DesktopWidgetsGeneralSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "general"
  }

  DesktopWidgetsClockSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "clock"
  }

  DesktopWidgetsMusicSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "music"
  }

  DesktopWidgetsWeatherSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "weather"
  }
}
