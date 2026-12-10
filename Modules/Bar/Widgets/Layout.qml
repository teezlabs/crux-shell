import QtQuick
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons
import qs.Widgets
import qs.Modules.Bar.Extras

// "TILE · MASTER": left is focused window's tiled/floating state, right is the active layout engine — both real Hyprland state.
Item {
  id: root

  property var screen: null
  property string section: ""
  property int sectionWidgetIndex: -1
  property bool vertical: false
  property bool invertChamfer: false

  property bool floating: false
  property string layoutName: "…"

  function refreshWindowState() {
    windowProc.running = true;
  }

  function refreshLayoutName() {
    layoutProc.running = true;
  }

  Process {
    id: windowProc
    command: ["hyprctl", "activewindow", "-j"]
    stdout: StdioCollector {
      id: windowCollector
      waitForEnd: true
    }
    onExited: exitCode => {
      try {
        var data = JSON.parse(windowCollector.text);
        root.floating = !!data.floating;
      } catch (e) {}
    }
  }

  Process {
    id: layoutProc
    command: ["hyprctl", "getoption", "general:layout", "-j"]
    stdout: StdioCollector {
      id: layoutCollector
      waitForEnd: true
    }
    onExited: exitCode => {
      try {
        var data = JSON.parse(layoutCollector.text);
        root.layoutName = (data.str || "?").toUpperCase();
      } catch (e) {}
    }
  }

  Component.onCompleted: {
    refreshWindowState();
    refreshLayoutName();
  }

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      root.refreshWindowState();
    }
  }

  implicitWidth: module.implicitWidth
  implicitHeight: module.implicitHeight
  width: implicitWidth
  height: implicitHeight

  BarModule {
    id: module
    invertChamfer: root.invertChamfer
    vertical: root.vertical

    Row {
      visible: !root.vertical
      spacing: 6

      NText {
        tracking: true
        text: root.floating ? "FLOAT" : "TILE"
        color: Colors.labelText
        size: NText.Size.Label
      }
      NText {
        text: "·"
        color: Colors.labelText
        size: NText.Size.Label
      }
      NText {
        tracking: true
        text: root.layoutName
        color: Colors.labelText
        size: NText.Size.Label
      }
    }

    Column {
      visible: root.vertical
      spacing: 2

      NText {
        tracking: true
        width: 24
        fitWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: root.floating ? "FLT" : "TILE"
        color: Colors.labelText
        size: NText.Size.LabelXs
      }
      NText {
        tracking: true
        width: 24
        fitWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: root.layoutName
        color: Colors.labelText
        size: NText.Size.LabelXs
      }
    }
  }
}
