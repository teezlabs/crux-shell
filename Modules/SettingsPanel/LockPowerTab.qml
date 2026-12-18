import QtQuick
import QtQuick.Layouts
import qs.Widgets

// Lock & Power tab: lock screen, idle and power menu.
ColumnLayout {
  id: root
  spacing: 14

  property string subTab: "lockScreen"

  property string initialSubTab: ""
  onInitialSubTabChanged: if (initialSubTab !== "")
                             root.subTab = initialSubTab

  NTabBar {
    Layout.fillWidth: true
    model: [
      {
        "id": "lockScreen",
        "label": "Lock screen"
      },
      {
        "id": "unlocking",
        "label": "Unlocking"
      },
      {
        "id": "lockMonitors",
        "label": "Lock monitors"
      },
      {
        "id": "idle",
        "label": "Idle"
      },
      {
        "id": "idleCommands",
        "label": "Idle commands"
      },
      {
        "id": "powerMenu",
        "label": "Power menu"
      }
    ]
    activeId: root.subTab
    onActivated: id => root.subTab = id
  }

  LockScreenAppearanceSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "lockScreen"
  }

  LockScreenBehaviorSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "unlocking"
  }

  LockScreenMonitorsSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "lockMonitors"
  }

  IdleBehaviorSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "idle"
  }

  IdleCustomSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "idleCommands"
  }

  SessionMenuTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "powerMenu"
  }
}
