import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Which MPRIS player the bar's media widget follows.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  readonly property var mprisPlayers: Mpris.players ? Mpris.players.values : []

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: 20

  SettingsSection {
    title: "Media"
    description: "Which MPRIS player the bar's media widget and popover show, when more than one is active."

    Flow {
      Layout.fillWidth: true
      spacing: 4

      Repeater {
        model: {
          var list = [{
              "id": "",
              "label": "Auto"
            }];
          var seen = {};
          for (var i = 0; i < root.mprisPlayers.length; i++) {
            var p = root.mprisPlayers[i];
            if (p && p.identity && !seen[p.identity]) {
              seen[p.identity] = true;
              list.push({
                "id": p.identity,
                "label": p.identity
              });
            }
          }
          return list;
        }

        delegate: Item {
          id: playerPill
          required property var modelData
          readonly property bool selected: Settings.data.audio.preferredMediaPlayer === modelData.id
          width: playerLabel.implicitWidth + 20
          height: 26

          Chamfer {
            anchors.fill: parent
            chamferSize: Tokens.chamferIcon
            cutTopRight: true
            cutBottomLeft: true
            fillColor: playerPill.selected ? Colors.primaryContainer : Colors.surfaceContainer
            strokeColor: playerPill.selected ? Colors.primary : Colors.outline
            strokeWidth: Tokens.borderModule
          }

          NText {
            tracking: true
            id: playerLabel
            anchors.centerIn: parent
            text: playerPill.modelData.label
            color: playerPill.selected ? Colors.primaryContainerText : Colors.surfaceText
            size: NText.Size.LabelXs
          }

          HoverHandler {
            cursorShape: Qt.PointingHandCursor
          }
          TapHandler {
            onTapped: Settings.data.audio.preferredMediaPlayer = playerPill.modelData.id
          }
        }
      }
    }

    NText {
      visible: root.mprisPlayers.length === 0
      text: "No MPRIS players currently detected — open one to pick it here."
      color: Colors.labelText
      size: NText.Size.BodySm
      wrapMode: Text.WordWrap
      Layout.fillWidth: true
    }
  }
  }
}
