import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.Commons
import qs.Services
import qs.Widgets

// Power menu: L/S/E/R/P select, arrows move, Enter confirms; actions set to confirm need a second press.
NPanelWindow {
  id: root

  popupName: "power"
  surfaceNamespace: "crux-power-menu"
  // No scrim: the tiles float over the blurred desktop.
  color: "transparent"

  readonly property var builtinActions: [
    {
      "label": "Lock",
      "display": "Lock",
      "key": "L",
      "tint": "primary",
      // loginctl lock-session needs a listening client, so call crux's lock screen directly.
      "run": ["qs", "ipc", "-c", "crux", "call", "lockscreen", "lock"]
    },
    {
      "label": "Suspend",
      "display": "Suspend",
      "key": "S",
      "tint": "",
      "run": ["sh", "-c", "systemctl suspend || loginctl suspend"]
    },
    {
      "label": "Logout",
      "display": "Log out",
      "key": "E",
      "tint": "",
      "run": ["sh", "-c", "hyprctl dispatch hl.dsp.exit()"]
    },
    {
      "label": "Reboot",
      "display": "Reboot",
      "key": "R",
      "tint": "tertiary",
      "run": ["sh", "-c", "systemctl reboot || loginctl reboot"]
    },
    {
      "label": "Shutdown",
      "display": "Shutdown",
      "key": "P",
      "tint": "error",
      "run": ["sh", "-c", "systemctl poweroff || loginctl poweroff"]
    }
  ]

  // The shown built-ins, with the user's own actions ahead of Reboot and Shutdown. `id` tells tiles apart, `hook` is the session hook's argument.
  readonly property var visibleActions: {
    const menu = Settings.data.sessionMenu;
    const builtins = root.builtinActions.filter(a => menu.enabledActions.indexOf(a.label) !== -1).map(a => Object.assign({}, a, {
        "id": a.label,
        "hook": a.label.toLowerCase(),
        "display": menu.actionNames[a.label] || a.display,
        "confirm": menu.confirmActions.indexOf(a.label) !== -1
      }));
    // Two shortcuts on one key cancel each other out, so a key that's taken is dropped.
    const taken = builtins.map(a => a.key);
    const custom = [];
    for (let i = 0; i < menu.customActions.length; i++) {
      const c = menu.customActions[i];
      if (!c.label || !c.command)
        continue;
      let key = (c.key || "").toUpperCase();
      if (taken.indexOf(key) !== -1)
        key = "";
      taken.push(key);
      custom.push({
        "id": "custom" + i,
        // The hook's argument lands in a shell command line, so only plain characters get through.
        "hook": c.label.toLowerCase().replace(/[^a-z0-9]+/g, "-"),
        "display": c.label,
        "key": key,
        "tint": "",
        "confirm": c.confirm === true,
        "run": ["sh", "-c", c.command]
      });
    }
    const split = builtins.findIndex(a => a.id === "Reboot" || a.id === "Shutdown");
    const at = split === -1 ? builtins.length : split;
    return builtins.slice(0, at).concat(custom, builtins.slice(at));
  }

  property int selectedIndex: 0
  property string armedId: ""

  Timer {
    id: armTimer
    interval: Settings.data.sessionMenu.confirmWindowMs
    onTriggered: root.armedId = ""
  }

  function activate(action) {
    if (!action)
      return;
    if (action.confirm && root.armedId !== action.id) {
      root.armedId = action.id;
      armTimer.restart();
      return;
    }
    root.visible = false;
    Hooks.runSessionHook(action.hook, () => Quickshell.execDetached(action.run));
  }

  onVisibleChanged: {
    if (!visible) {
      armedId = "";
    } else {
      selectedIndex = Math.max(0, visibleActions.findIndex(a => a.id === "Lock"));
    }
  }

  Shortcut {
    sequence: "Left"
    enabled: root.visible
    onActivated: root.selectedIndex = Math.max(0, root.selectedIndex - 1)
  }
  Shortcut {
    sequence: "Right"
    enabled: root.visible
    onActivated: root.selectedIndex = Math.min(root.visibleActions.length - 1, root.selectedIndex + 1)
  }
  Shortcut {
    sequence: "Return"
    enabled: root.visible
    onActivated: root.activate(root.visibleActions[root.selectedIndex])
  }
  Instantiator {
    model: root.visibleActions.filter(a => a.key !== "")
    Shortcut {
      required property var modelData
      sequence: modelData.key
      enabled: root.visible
      onActivated: {
        root.selectedIndex = root.visibleActions.findIndex(a => a.id === modelData.id);
        root.activate(modelData);
      }
    }
  }

  // Nearly transparent backdrop that gives Hyprland something to blur behind the tiles.
  Chamfer {
    readonly property int pad: 20
    x: layout.x - pad
    y: layout.y - pad
    width: layout.width + pad * 2
    height: layout.height + pad * 2
    chamferSize: Tokens.chamferPanel
    cutTopRight: true
    cutBottomLeft: true
    fillColor: Colors.alpha(Colors.surface, 0.18)
    strokeColor: Colors.alpha(Colors.outline, 0.4)
    strokeWidth: Tokens.borderModule
    // No shadow: its soft pixels get blurred into a halo under this namespace's blur threshold.
    rimLight: true
  }

  ColumnLayout {
    id: layout
    anchors.centerIn: parent
    spacing: 12

    Row {
      Layout.alignment: Qt.AlignHCenter
      spacing: 2

      Repeater {
        model: root.visibleActions

        delegate: Item {
          id: tile
          required property var modelData
          required property int index
          readonly property bool selected: index === root.selectedIndex
          readonly property bool armed: root.armedId === modelData.id
          // Only REBOOT/SHUTDOWN carry a permanent tint; others (incl. LOCK) are neutral until selected.
          readonly property bool hasPermanentTint: modelData.tint === "error" || modelData.tint === "tertiary"
          readonly property color permanentTint: modelData.tint === "error" ? Colors.error : Colors.tertiary
          readonly property color accentColor: tile.hasPermanentTint ? tile.permanentTint : Colors.primary

          width: 108
          height: 108

          Chamfer {
            anchors.fill: parent
            chamferSize: 10 // spec §6.9: "each chamfered 10px" (an explicit override of the shared 8-10px tier)
            cutTopRight: true
            cutBottomLeft: true
            // Spec: LOCK is default-focused with a flat primary_container fill.
            fillColor: Colors.alpha(tile.selected ? Colors.primaryContainer : Colors.surfaceContainer, Tokens.barModuleOpacity)
            shadow: true
            shadowBlur: Tokens.shadowBlurCard
            shadowOpacity: Tokens.shadowOpacityCard
            shadowOffset: Tokens.shadowOffsetCard
            rimLight: true
            rimOpacity: Tokens.rimOpacityCard
            strokeColor: tile.armed ? Colors.error : (tile.hasPermanentTint ? tile.permanentTint : (tile.selected ? Colors.primary : Colors.outline))
            strokeWidth: tile.selected || tile.armed ? 2 : Tokens.borderModule
          }

          Column {
            anchors.centerIn: parent
            spacing: 8

            Rectangle {
              anchors.horizontalCenter: parent.horizontalCenter
              width: 20
              height: 20
              color: "transparent"
              border.color: tile.armed ? Colors.error : (tile.hasPermanentTint ? tile.permanentTint : (tile.selected ? Colors.primary : Colors.labelText))
              border.width: 2
            }

            NText {
              tracking: true
              anchors.horizontalCenter: parent.horizontalCenter
              width: Math.min(implicitWidth, tile.width - Tokens.spaceLg)
              text: tile.armed ? "CONFIRM?" : tile.modelData.display.toUpperCase()
              color: tile.armed ? Colors.error : (tile.modelData.tint === "error" ? Colors.error : (tile.selected ? Colors.primary : Colors.surfaceText))
              size: NText.Size.Label
              font.weight: Font.DemiBold
            }

            NText {
              anchors.horizontalCenter: parent.horizontalCenter
              // A blank keeps tiles without a key lined up with the rest.
              text: tile.modelData.key || " "
              color: Colors.labelText
              size: NText.Size.LabelXs
            }
          }

          HoverHandler {
            cursorShape: Qt.PointingHandCursor
            onHoveredChanged: if (hovered)
              root.selectedIndex = tile.index
          }
          TapHandler {
            onTapped: root.activate(tile.modelData)
          }
        }
      }
    }

    NText {
      tracking: true
      Layout.alignment: Qt.AlignHCenter
      text: "←→ SELECT · ⏎ CONFIRM · ESC CANCEL"
      color: Colors.labelText
      size: NText.Size.LabelXs
    }
  }
}
