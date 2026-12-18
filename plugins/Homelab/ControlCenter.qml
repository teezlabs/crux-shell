import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.Commons
import qs.Modules.ControlCenter
import qs.Services
import qs.Widgets

// Pings the hosts from the plugin's settings page while the Control Center is open.
CcCard {
  id: root

  property bool active: false
  signal requestClose

  readonly property var conf: Plugins.config("Homelab")
  // [{name, address}] from "name=address" entries.
  readonly property var hosts: {
    const out = [];
    for (const entry of (root.conf.hosts || [])) {
      const at = entry.indexOf("=");
      if (at > 0)
        out.push({
          "name": entry.slice(0, at).trim(),
          "address": entry.slice(at + 1).trim()
        });
    }
    return out;
  }
  // name -> {up, ms}; a host missing here hasn't been checked yet.
  property var status: ({})
  readonly property int upCount: root.hosts.filter(h => root.status[h.name] && root.status[h.name].up).length

  function check(): void {
    if (checkProc.running || root.hosts.length === 0)
      return;
    const args = [];
    for (const h of root.hosts)
      args.push(h.name, h.address);
    checkProc.command = ["sh", "-c", "while [ $# -gt 1 ]; do n=$1 a=$2; shift 2; (if out=$(ping -c1 -W1 -- \"$a\" 2>/dev/null); then echo \"$n 1 $(printf '%s' \"$out\" | sed -n 's/.*time=\\([0-9.]*\\).*/\\1/p')\"; else echo \"$n 0\"; fi) & done; wait", "sh"].concat(args);
    checkProc.running = true;
  }

  onHostsChanged: root.status = ({})

  Timer {
    interval: 30000
    running: root.active && root.hosts.length > 0
    repeat: true
    triggeredOnStart: true
    onTriggered: root.check()
  }

  Process {
    id: checkProc
    stdout: StdioCollector {
      id: checkOut
      waitForEnd: true
    }
    onExited: exitCode => {
      const next = {};
      for (const line of checkOut.text.split("\n")) {
        const parts = line.trim().split(" ");
        if (parts.length >= 2)
          next[parts[0]] = {
            "up": parts[1] === "1",
            "ms": parts.length > 2 && parts[2] !== "" ? Math.round(parseFloat(parts[2])) : -1
          };
      }
      root.status = next;
    }
  }

  spacing: Tokens.spaceSm

  RowLayout {
    Layout.fillWidth: true
    spacing: Tokens.spaceSm

    NSymbol {
      name: "dns"
      size: 16
      color: Colors.primary
    }
    NText {
      text: "HOMELAB"
      tracking: true
      size: NText.Size.LabelXs
      font.weight: Font.DemiBold
      color: Colors.labelText
    }
    NText {
      Layout.fillWidth: true
      text: Object.keys(root.status).length === 0 ? "" : root.upCount + "/" + root.hosts.length + " up"
      size: NText.Size.Caption
      color: root.upCount === root.hosts.length ? Colors.primary : Colors.tertiary
    }
    NText {
      visible: !!root.conf.dashboardUrl
      text: "DASHBOARD"
      tracking: true
      size: NText.Size.LabelXs
      font.weight: Font.DemiBold
      color: dashHover.hovered ? Colors.primary : Colors.labelText

      HoverHandler {
        id: dashHover
        cursorShape: Qt.PointingHandCursor
      }
      TapHandler {
        onTapped: {
          root.requestClose();
          Qt.openUrlExternally(root.conf.dashboardUrl);
        }
      }
    }
  }

  NText {
    visible: root.hosts.length === 0
    text: "Add your hosts in Settings → Plugins → Homelab."
    size: NText.Size.Caption
    color: Colors.labelText
    wrapMode: Text.WordWrap
    Layout.fillWidth: true
  }

  GridLayout {
    Layout.fillWidth: true
    columns: 3
    uniformCellWidths: true
    rowSpacing: Tokens.spaceXs
    columnSpacing: Tokens.spaceXs

    Repeater {
      model: root.hosts

      delegate: Item {
        id: hostCell
        required property var modelData
        readonly property var hostState: root.status[modelData.name]
        readonly property bool known: !!hostCell.hostState
        readonly property bool up: hostCell.known && hostCell.hostState.up
        Layout.fillWidth: true
        implicitHeight: 30

        Chamfer {
          anchors.fill: parent
          chamferSize: Tokens.chamferIcon
          cutTopRight: true
          cutBottomLeft: true
          fillColor: Colors.surfaceContainerLow
          strokeColor: hostCell.known && !hostCell.up ? Colors.alpha(Colors.error, Tokens.destructiveBorderAlpha * 2) : Colors.outlineVariant
          strokeWidth: Tokens.borderModule
        }

        RowLayout {
          anchors.fill: parent
          anchors.leftMargin: Tokens.spaceMd
          anchors.rightMargin: Tokens.spaceMd
          spacing: Tokens.spaceSm

          // Status square: up, down, or not checked yet.
          Rectangle {
            Layout.preferredWidth: 6
            Layout.preferredHeight: 6
            color: !hostCell.known ? Colors.disabledText : hostCell.up ? Colors.primary : Colors.error
          }
          NText {
            Layout.fillWidth: true
            text: hostCell.modelData.name
            size: NText.Size.Caption
            color: hostCell.known && !hostCell.up ? Colors.error : Colors.surfaceText
          }
          NText {
            visible: hostCell.up && hostCell.hostState.ms >= 0
            text: hostCell.up ? (hostCell.hostState.ms < 1 ? "<1" : hostCell.hostState.ms) + "ms" : ""
            size: NText.Size.LabelXs
            color: Colors.labelText
          }
        }
      }
    }
  }
}
