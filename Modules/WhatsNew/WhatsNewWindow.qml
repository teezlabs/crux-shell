import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Services
import qs.Widgets

// What changed in the last release. Opens by itself once, on the focused monitor; later from Home, About or IPC.
NPanelWindow {
  id: root

  popupName: "whatsNew"

  property bool focusedHere: !!Hyprland.focusedMonitor && !!root.targetScreen && Hyprland.focusedMonitor.name === root.targetScreen.name
  property bool fullscreenHere: !!Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.hasFullscreen
  readonly property bool wanted: WhatsNew.unseen && root.focusedHere
  property bool _shown: false

  onWantedChanged: root.offer()
  Component.onCompleted: root.offer()

  function offer(): void {
    if (!root.wanted || WhatsNew.offered)
      return;
    WhatsNew.offered = true;
    // Not over a game or a film; the next start offers it again.
    if (!root.fullscreenHere)
      root.visible = true;
  }

  // Seen once it's closed, so a restart while it's open shows it again.
  onVisibleChanged: {
    if (root.visible)
      root._shown = true;
    else if (root._shown)
      WhatsNew.markSeen();
  }

  function openPage(page: string): void {
    root.visible = false;
    Popups.openTab("settings", root.targetScreen, page);
  }

  Item {
    id: card
    anchors.centerIn: parent
    width: 620
    height: Math.min(parent.height - Tokens.spaceXl * 4, content.implicitHeight + Tokens.spaceXl * 4)

    Chamfer {
      anchors.fill: parent
      chamferSize: Tokens.chamferPanel
      cutTopRight: true
      cutBottomLeft: true
      fillColor: Colors.alpha(Colors.barSurface, Tokens.panelOpacity)
      strokeColor: Colors.outline
      strokeWidth: Tokens.borderPanel
      shadow: true
      rimLight: true
    }

    // Keeps clicks on the card from closing it.
    MouseArea {
      anchors.fill: parent
    }

    ColumnLayout {
      id: content
      anchors.fill: parent
      anchors.margins: Tokens.spaceXl * 2
      spacing: Tokens.spaceXl * 1.5

      ColumnLayout {
        Layout.fillWidth: true
        spacing: Tokens.spaceSm

        NText {
          text: "What's new"
          size: NText.Size.Title
          font.pixelSize: Math.round(Tokens.titleSize * 0.75)
        }
        NText {
          text: WhatsNew.latest ? "crux " + WhatsNew.latest.version + " · " + WhatsNew.latest.date : ""
          color: Colors.hintText
        }
      }

      NScrollView {
        id: scroll
        Layout.fillWidth: true
        Layout.fillHeight: true
        implicitHeight: list.implicitHeight
        contentHeight: list.implicitHeight

        ColumnLayout {
          id: list
          width: scroll.width
          spacing: Tokens.spaceSm

          Repeater {
            model: WhatsNew.latest ? WhatsNew.latest.items : []

            delegate: Item {
              id: row
              required property var modelData
              readonly property bool leads: modelData.page !== ""
              Layout.fillWidth: true
              implicitHeight: texts.implicitHeight + Tokens.spaceLg * 2

              Chamfer {
                anchors.fill: parent
                chamferSize: Tokens.chamferIcon
                cutTopRight: true
                cutBottomLeft: true
                fillColor: row.leads && rowHover.hovered ? Colors.flatHover : Colors.flatFill
              }

              NSymbol {
                id: symbol
                anchors.left: parent.left
                anchors.leftMargin: Tokens.spaceXl
                anchors.verticalCenter: parent.verticalCenter
                name: row.modelData.symbol
                size: 22
                color: Colors.primary
              }

              ColumnLayout {
                id: texts
                anchors.left: symbol.right
                anchors.leftMargin: Tokens.spaceXl
                anchors.right: arrow.left
                anchors.rightMargin: Tokens.spaceLg
                anchors.verticalCenter: parent.verticalCenter
                spacing: Tokens.spaceSm

                NText {
                  Layout.fillWidth: true
                  text: row.modelData.title
                  size: NText.Size.BodyLg
                  wrapMode: Text.WordWrap
                }
                NText {
                  Layout.fillWidth: true
                  text: row.modelData.text
                  color: Colors.hintText
                  wrapMode: Text.WordWrap
                }
              }

              NSymbol {
                id: arrow
                anchors.right: parent.right
                anchors.rightMargin: Tokens.spaceLg
                anchors.verticalCenter: parent.verticalCenter
                visible: row.leads
                name: "chevron_right"
                color: rowHover.hovered ? Colors.primary : Colors.hintText
              }

              HoverHandler {
                id: rowHover
                cursorShape: row.leads ? Qt.PointingHandCursor : Qt.ArrowCursor
              }
              TapHandler {
                enabled: row.leads
                onTapped: root.openPage(row.modelData.page)
              }
            }
          }
        }
      }

      RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spaceMd

        FlatButton {
          text: "All releases"
          onClicked: {
            root.visible = false;
            Qt.openUrlExternally("https://github.com/teezlabs/crux-shell/releases");
          }
        }
        Item {
          Layout.fillWidth: true
        }
        FlatButton {
          text: "Got it"
          variant: "accent"
          onClicked: root.visible = false
        }
      }
    }
  }
}
