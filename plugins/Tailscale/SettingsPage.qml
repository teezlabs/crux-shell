import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets
import "."

// Connection, devices and the switches people change.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  // True while the settings window is open on this page.
  property bool active: false
  property bool _counted: false
  function _count(on: bool): void {
    if (on === root._counted)
      return;
    root._counted = on;
    TailscaleState.watchers += on ? 1 : -1;
  }
  onActiveChanged: root._count(root.active)
  Component.onDestruction: root._count(false)

  function copy(address: string): void {
    if (address === "")
      return;
    Quickshell.clipboardText = address;
    Toast.show("Copied " + address);
  }

  function ago(ms: real): string {
    if (ms <= 0)
      return "offline";
    const min = Math.max(1, Math.floor((Date.now() - ms) / 60000));
    if (min < 60)
      return min + "m ago";
    return min < 1440 ? Math.floor(min / 60) + "h ago" : Math.floor(min / 1440) + "d ago";
  }

  component CopyRow: Item {
    id: row
    property string name: ""
    property string address: ""
    property string detail: ""
    property bool online: true
    Layout.fillWidth: true
    implicitHeight: 32

    Rectangle {
      anchors.fill: parent
      color: rowHover.hovered ? Colors.flatFill : "transparent"
    }
    RowLayout {
      anchors.fill: parent
      anchors.leftMargin: Tokens.spaceMd
      anchors.rightMargin: Tokens.spaceMd
      spacing: Tokens.spaceLg

      Rectangle {
        Layout.preferredWidth: 6
        Layout.preferredHeight: 6
        color: row.online ? Colors.primary : Colors.disabledText
      }
      NText {
        Layout.fillWidth: true
        text: row.name
        size: NText.Size.BodyLg
        color: row.online ? Colors.surfaceText : Colors.hintText
      }
      NText {
        text: row.detail
        color: Colors.hintText
      }
      NText {
        Layout.preferredWidth: 130
        horizontalAlignment: Text.AlignRight
        text: row.address
        color: rowHover.hovered ? Colors.primary : Colors.surfaceTextMuted
      }
    }
    HoverHandler {
      id: rowHover
      cursorShape: Qt.PointingHandCursor
    }
    TapHandler {
      onTapped: root.copy(row.address)
    }
  }

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

    SettingsSection {
      SettingRow {
        label: !TailscaleState.available ? "Tailscale isn't running" : TailscaleState.busy ? (TailscaleState.active ? "Disconnecting…" : "Connecting…") : TailscaleState.active ? "Connected" : "Disconnected"
        description: !TailscaleState.available ? "Install it, then start the tailscaled service." : TailscaleState.needsLogin ? "Log in first: run tailscale login in a terminal." : ""
        FlatToggle {
          visible: TailscaleState.available && !TailscaleState.needsLogin
          enabled: !TailscaleState.busy
          opacity: enabled ? 1 : 0.5
          checked: TailscaleState.active
          onToggled: TailscaleState.toggle()
        }
      }

      NText {
        visible: TailscaleState.lastError !== ""
        text: TailscaleState.lastError
        color: Colors.error
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }

    SettingsSection {
      visible: TailscaleState.active
      title: "Devices"
      description: TailscaleState.onlineCount + " of " + TailscaleState.devices.length + " others online. Click one to copy its address."

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 0

        CopyRow {
          name: TailscaleState.name
          address: TailscaleState.address
          detail: "this PC"
        }
        Repeater {
          model: TailscaleState.devices
          delegate: CopyRow {
            required property var modelData
            name: modelData.name
            address: modelData.address
            online: modelData.online
            detail: modelData.online ? modelData.os : root.ago(modelData.lastSeen)
          }
        }
      }
    }

    SettingsSection {
      visible: TailscaleState.active && TailscaleState.prefsKnown
      title: "Options"

      SettingRow {
        label: "Use Tailscale DNS"
        description: "Reach devices by name"
        FlatToggle {
          checked: TailscaleState.acceptDns
          onToggled: checked => TailscaleState.setPref("accept-dns", checked)
        }
      }
      SettingRow {
        label: "Use shared networks"
        description: "Reach networks your other devices share"
        FlatToggle {
          checked: TailscaleState.acceptRoutes
          onToggled: checked => TailscaleState.setPref("accept-routes", checked)
        }
      }
      SettingRow {
        label: "Block incoming connections"
        description: "Your other devices can't connect to this PC"
        FlatToggle {
          checked: TailscaleState.shieldsUp
          onToggled: checked => TailscaleState.setPref("shields-up", checked)
        }
      }
    }
  }
}
