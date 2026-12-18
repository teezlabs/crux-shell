import QtQuick
import QtQuick.Layouts
import qs.Widgets

// Advanced tab. Hooks and Plugins keep their own subtabs, reached as "hooks/<id>" and "plugins/<id>".
ColumnLayout {
  id: root
  spacing: 14

  property var targetScreen: null
  property string subTab: "region"

  property string initialSubTab: ""
  onInitialSubTabChanged: if (initialSubTab !== "")
                             root.subTab = initialSubTab.split("/")[0]

  function nested(id: string): string {
    const parts = root.initialSubTab.split("/");
    return parts[0] === id && parts.length > 1 ? parts[1] : "";
  }

  NTabBar {
    Layout.fillWidth: true
    model: [
      {
        "id": "region",
        "label": "Region"
      },
      {
        "id": "keybinds",
        "label": "Keybinds"
      },
      {
        "id": "stats",
        "label": "System stats"
      },
      {
        "id": "updates",
        "label": "Updates"
      },
      {
        "id": "hooks",
        "label": "Hooks"
      },
      {
        "id": "plugins",
        "label": "Plugins"
      }
    ]
    activeId: root.subTab
    onActivated: id => root.subTab = id
  }

  AdvancedRegionSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "region"
  }

  GeneralKeybindsSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "keybinds"
  }

  SystemMonitorTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "stats"
  }

  UpdatesTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "updates"
  }

  HooksTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "hooks"
    targetScreen: root.targetScreen
    initialSubTab: root.nested("hooks")
  }

  PluginsTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "plugins"
    initialSubTab: root.nested("plugins")
  }
}
