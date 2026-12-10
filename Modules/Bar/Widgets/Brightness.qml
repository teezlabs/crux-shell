import QtQuick
import Quickshell
import Quickshell.Io
import qs.Widgets
import qs.Commons
import qs.Modules.Bar.Extras

// Internal-backlight brightness readout + scroll-to-adjust via brightnessctl. No DDC/external-monitor support (not needed on this hardware).
Item {
  id: root

  property var screen: null
  property string section: ""
  property int sectionWidgetIndex: -1
  property bool vertical: false
  property bool invertChamfer: false

  property string backlightDevice: ""
  property real maxBrightness: 100
  property real brightness: 0 // 0..1
  property real queuedBrightness: NaN
  property bool available: false

  readonly property int percent: Math.round(root.brightness * 100)

  implicitWidth: root.available ? module.implicitWidth : 0
  implicitHeight: root.available ? module.implicitHeight : 0
  width: implicitWidth
  height: implicitHeight
  visible: root.available
  opacity: root.available ? 1.0 : 0.0

  function _clamp(value) {
    var min = Settings.data.brightness.enforceMinimum ? 0.01 : 0;
    return Math.max(min, Math.min(1, value));
  }

  function setBrightness(value) {
    var clamped = root._clamp(value);
    root.brightness = clamped; // optimistic UI update
    root.queuedBrightness = clamped;
    // Throttle, not debounce: a steady scroll must not keep pushing the write back.
    if (!setDebounce.running && !setProc.running)
      setDebounce.start();
  }

  function adjustBrightness(delta) {
    root.setBrightness(root.brightness + delta);
  }

  Timer {
    id: setDebounce
    interval: 60
    onTriggered: {
      if (isNaN(root.queuedBrightness) || root.backlightDevice === "")
        return;
      var rounded = Math.round(root.queuedBrightness * 100);
      var args = ["brightnessctl", "-d", root.backlightDevice, "s", rounded + "%"];
      if (Settings.data.brightness.enforceMinimum)
        args.push("-n");
      setProc.command = args;
      setProc.running = true;
      root.queuedBrightness = NaN;
    }
  }

  Process {
    id: setProc
    onExited: {
      if (!isNaN(root.queuedBrightness))
        setDebounce.restart();
    }
  }

  // First internal backlight: device basename, current and max, one per line.
  Process {
    id: detectProc
    command: ["sh", "-c", "for dev in /sys/class/backlight/*; do if [ -f \"$dev/brightness\" ] && [ -f \"$dev/max_brightness\" ]; then basename \"$dev\"; cat \"$dev/brightness\"; cat \"$dev/max_brightness\"; break; fi; done"]
    stdout: StdioCollector {
      onStreamFinished: {
        var lines = text.trim().split("\n");
        if (lines.length < 3 || lines[0] === "") {
          root.available = false;
          return;
        }
        var current = parseInt(lines[1]);
        var max = parseInt(lines[2]);
        if (isNaN(current) || isNaN(max) || max <= 0) {
          root.available = false;
          return;
        }
        root.backlightDevice = lines[0];
        root.maxBrightness = max;
        // Our own writes fire the watcher; don't snap back mid-scroll.
        if (isNaN(root.queuedBrightness) && !setDebounce.running && !setProc.running)
          root.brightness = current / max;
        root.available = true;
      }
    }
  }

  // Picks up brightness changes made outside crux.
  FileView {
    id: brightnessWatcher
    path: root.backlightDevice !== "" ? "/sys/class/backlight/" + root.backlightDevice + "/brightness" : ""
    watchChanges: path !== ""
    onFileChanged: Qt.callLater(function () {
      detectProc.running = true;
    })
  }

  Component.onCompleted: detectProc.running = true

  BarModule {
    id: module
    invertChamfer: root.invertChamfer
    vertical: root.vertical
    topPadding: 8
    bottomPadding: 8

    Row {
      visible: !root.vertical
      spacing: 10

      StatText {
        label: "BRI"
        value: root.percent + "%"
        valueColor: Colors.surfaceText
      }
    }

    Column {
      visible: root.vertical
      spacing: 8

      Column {
        width: 24
        NText {
          tracking: true
          width: 24
          fitWidth: true
          horizontalAlignment: Text.AlignHCenter
          text: root.percent + "%"
          color: Colors.surfaceText
          size: NText.Size.LabelXs
        }
        NText {
          tracking: true
          width: 24
          fitWidth: true
          horizontalAlignment: Text.AlignHCenter
          text: "BRI"
          color: Colors.labelText
          font.pixelSize: Tokens.labelXsSize - 1
          font.letterSpacing: Tokens.labelXsSize * Tokens.labelXsTracking
        }
      }
    }
  }

  HoverHandler {
    cursorShape: Qt.PointingHandCursor
    onHoveredChanged: {
      if (hovered)
        TooltipService.show(root, "Brightness " + root.percent + "%");
      else
        TooltipService.hide();
    }
  }

  TapHandler {
    onTapped: {
      TooltipService.hideImmediately();
      var pos = root.mapToItem(null, 0, 0);
      Popups.openFrom("brightness", root.screen, pos.x, pos.y, root.width, root.height);
    }
  }

  WheelHandler {
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    onWheel: function (event) {
      // Touchpad scroll-end events carry a zero delta; treating them as "down" cost 5% on every lift.
      if (event.angleDelta.y === 0)
        return;
      var step = Settings.data.brightness.step / 100.0;
      root.adjustBrightness(event.angleDelta.y > 0 ? step : -step);
    }
  }

  onPercentChanged: if (TooltipService.anchorItem === root)
    TooltipService.text = "Brightness " + root.percent + "%"
}
