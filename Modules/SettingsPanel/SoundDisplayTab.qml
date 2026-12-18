import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Services
import qs.Widgets

// Sound & Display tab: audio and screen subtabs.
ColumnLayout {
  id: root
  spacing: 14

  property string subTab: "volume"

  property string initialSubTab: ""
  onInitialSubTabChanged: if (initialSubTab !== "")
                             root.subTab = initialSubTab

  // Keep-or-revert during a Monitors trial, above the subtabs so it stays in view however the page is scrolled.
  Item {
    visible: Monitors.trialActive
    Layout.fillWidth: true
    implicitHeight: trialRow.implicitHeight + Tokens.spaceMd * 2

    Chamfer {
      anchors.fill: parent
      chamferSize: Tokens.chamferModule
      cutTopRight: true
      cutBottomLeft: true
      fillColor: Colors.alpha(Colors.primary, 0.1)
      strokeColor: Colors.primary
      strokeWidth: Tokens.borderModule
    }
    RowLayout {
      id: trialRow
      anchors.fill: parent
      anchors.margins: Tokens.spaceMd
      anchors.leftMargin: Tokens.spaceLg
      spacing: Tokens.spaceMd

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 0
        NText {
          text: "KEEP THIS DISPLAY LAYOUT?"
          tracking: true
          size: NText.Size.LabelXs
          font.weight: Font.DemiBold
          color: Colors.primary
        }
        NText {
          text: "Going back in " + Monitors.trialRemaining + "s"
          size: NText.Size.BodySm
          color: Colors.surfaceText
        }
      }
      NButton {
        text: "Revert"
        onClicked: Monitors.revert()
      }
      NButton {
        text: "Keep"
        variant: "accent"
        onClicked: Monitors.keep()
      }
    }
  }

  NTabBar {
    Layout.fillWidth: true
    model: [
      {
        "id": "volume",
        "label": "Volume"
      },
      {
        "id": "devices",
        "label": "Audio devices"
      },
      {
        "id": "media",
        "label": "Media"
      },
      {
        "id": "monitors",
        "label": "Monitors"
      },
      {
        "id": "brightness",
        "label": "Brightness"
      },
      {
        "id": "nightLight",
        "label": "Night light"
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

  DisplayMonitorsSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "monitors"
  }

  DisplayBrightnessSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "brightness"
  }

  DisplayNightLightSubTab {
    Layout.fillWidth: true
    Layout.fillHeight: true
    visible: root.subTab === "nightLight"
  }
}
