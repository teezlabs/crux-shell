import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets
import "."

NScrollView {
  id: root
  contentHeight: col.implicitHeight

  property string ipField: HueBridge.bridgeIp

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

  SettingsSection {
    title: "Bridge"
    description: HueBridge.paired ? "Paired with bridge at " + HueBridge.bridgeIp + "." : "Not paired yet."

    SettingRow {
      Layout.fillWidth: true
      label: "Bridge IP"
      visible: !HueBridge.paired

      FlatTextInput {
        id: ipInput
        Layout.fillWidth: true
        height: 28
        text: root.ipField
        onTextChanged: root.ipField = text
      }

      Rectangle {
        implicitWidth: discoverLabel.implicitWidth + 20
        implicitHeight: 28
        color: Colors.flatFill

        NText {
          id: discoverLabel
          anchors.centerIn: parent
          text: HueBridge.discovering ? "…" : "Discover"
          color: (HueBridge.discovering || HueBridge.pairing) ? Colors.disabledText : Colors.surfaceText
          size: NText.Size.BodyLg
        }

        HoverHandler {
          enabled: !HueBridge.discovering && !HueBridge.pairing
          cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
          enabled: !HueBridge.discovering && !HueBridge.pairing
          onTapped: HueBridge.discoverBridge()
        }
      }
    }

    NText {
      Layout.fillWidth: true
      visible: HueBridge.discoveryError !== ""
      text: HueBridge.discoveryError
      color: Colors.error
      size: NText.Size.BodyLg
      wrapMode: Text.WordWrap
    }

    RowLayout {
      Layout.fillWidth: true
      spacing: 10
      visible: !HueBridge.paired && !HueBridge.pairing

      Item {
        Layout.fillWidth: true
      }

      Rectangle {
        implicitWidth: pairLabel.implicitWidth + 20
        implicitHeight: 28
        color: root.ipField.trim() !== "" ? Colors.flatActive : Colors.flatFill

        NText {
          id: pairLabel
          anchors.centerIn: parent
          text: "Pair"
          color: root.ipField.trim() !== "" ? Colors.primary : Colors.disabledText
          size: NText.Size.BodyLg
        }

        HoverHandler {
          enabled: root.ipField.trim() !== ""
          cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
          enabled: root.ipField.trim() !== ""
          onTapped: HueBridge.startPairing(root.ipField)
        }
      }
    }

    RowLayout {
      Layout.fillWidth: true
      spacing: 10
      visible: HueBridge.pairing

      NText {
        Layout.fillWidth: true
        text: "Press the bridge's link button… (" + HueBridge.pairingSecondsLeft + "s)"
        color: Colors.hintText
        size: NText.Size.BodyLg
        wrapMode: Text.WordWrap
      }

      NText {
        tracking: true
        text: "Cancel"
        color: Colors.error
        size: NText.Size.Caption

        HoverHandler {
          cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
          onTapped: HueBridge.cancelPairing()
        }
      }
    }

    NText {
      Layout.fillWidth: true
      visible: HueBridge.pairingError !== ""
      text: HueBridge.pairingError
      color: Colors.error
      size: NText.Size.BodyLg
      wrapMode: Text.WordWrap
    }

    RowLayout {
      Layout.fillWidth: true
      spacing: 10
      visible: HueBridge.paired

      Item {
        Layout.fillWidth: true
      }

      NText {
        tracking: true
        text: "Forget"
        color: Colors.error
        size: NText.Size.Caption

        HoverHandler {
          cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
          onTapped: HueBridge.forget()
        }
      }
    }
  }

  SettingsSection {
    title: "Rooms & zones"
    description: "The one the bar widget controls."
    visible: HueBridge.paired

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 4

      Repeater {
        model: HueBridge.groups

        delegate: Rectangle {
          id: groupRow
          required property var modelData
          Layout.fillWidth: true
          height: 34
          readonly property bool isSelected: HueBridge.selectedGroupId === modelData.groupId
          color: groupRow.isSelected ? "transparent" : (hoverGroup.hovered ? Colors.flatFill : "transparent")

          RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8

            Text {
              text: groupRow.isSelected ? "●" : "○"
              color: groupRow.isSelected ? Colors.primary : Colors.hintText
              font.pixelSize: Tokens.bodySize
            }

            NText {
              text: groupRow.modelData.name
              color: groupRow.isSelected ? Colors.primary : Colors.surfaceText
              size: NText.Size.BodyLg
              elide: Text.ElideRight
              Layout.fillWidth: true
            }
          }

          HoverHandler {
            id: hoverGroup
            cursorShape: Qt.PointingHandCursor
          }
          TapHandler {
            onTapped: HueBridge.selectGroup(groupRow.modelData.groupId, groupRow.modelData.name)
          }
        }
      }

      NText {
        visible: HueBridge.groups.length === 0
        text: "No rooms/zones found."
        color: Colors.hintText
        size: NText.Size.BodyLg
      }
    }

    RowLayout {
      Layout.fillWidth: true

      Item {
        Layout.fillWidth: true
      }

      NText {
        tracking: true
        text: HueBridge.fetchingGroups ? "Refreshing…" : "Refresh"
        color: HueBridge.fetchingGroups ? Colors.disabledText : Colors.primary
        size: NText.Size.Caption

        HoverHandler {
          enabled: !HueBridge.fetchingGroups
          cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
          enabled: !HueBridge.fetchingGroups
          onTapped: HueBridge.fetchGroups()
        }
      }
    }

    NText {
      Layout.fillWidth: true
      visible: HueBridge.groupsError !== ""
      text: HueBridge.groupsError
      color: Colors.error
      size: NText.Size.BodyLg
      wrapMode: Text.WordWrap
    }
  }
  }
}
