import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Services
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// NetworkManager VPN profiles.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  readonly property var vpnList: NetworkManager.vpnConnections

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

    SettingsSection {
      description: "Click one to connect or disconnect."

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 4

        Repeater {
          model: root.vpnList

          delegate: Item {
            id: vpnRow
            required property var modelData
            Layout.fillWidth: true
            height: 32

            Rectangle {
              anchors.fill: parent
              color: vpnRow.modelData.active ? "transparent" : (vpnHover.hovered ? Colors.flatFill : "transparent")
            }

            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: 8
              anchors.rightMargin: 8

              Text {
                text: vpnRow.modelData.active ? "●" : "○"
                color: vpnRow.modelData.active ? Colors.primary : Colors.hintText
                font.pixelSize: Tokens.bodySize
              }
              NText {
                text: vpnRow.modelData.name
                color: vpnRow.modelData.active ? Colors.primary : Colors.surfaceText
                size: NText.Size.BodyLg
                elide: Text.ElideRight
                Layout.fillWidth: true
              }
              NText {
                text: vpnRow.modelData.active ? "connected" : "disconnected"
                color: Colors.hintText
                size: NText.Size.Body
              }
            }

            HoverHandler {
              id: vpnHover
              cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
              onTapped: {
                NetworkManager.setVpn(vpnRow.modelData.uuid, !vpnRow.modelData.active);
              }
            }
          }
        }

        NText {
          visible: root.vpnList.length === 0
          text: "No VPN connections set up in NetworkManager. For Tailscale, turn on its plugin."
          color: Colors.hintText
          size: NText.Size.BodyLg
        }
      }
    }
  }
}
