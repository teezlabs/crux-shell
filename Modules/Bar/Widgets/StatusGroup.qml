import QtQuick
import Quickshell
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import qs.Commons
import qs.Widgets
import qs.Modules.Bar.Extras

// Merged NET/VOL/BAT module (spec §6.1); click opens Control Center. BAT shows only with a UPower system battery.
Item {
  id: root

  property var screen: null
  property string section: ""
  property int sectionWidgetIndex: -1
  property bool vertical: false
  property bool invertChamfer: false

  readonly property var wifiDevice: {
    var devices = Networking.devices ? Networking.devices.values : [];
    for (var i = 0; i < devices.length; i++) {
      if (devices[i] && devices[i].type === DeviceType.Wifi)
        return devices[i];
    }
    return null;
  }
  readonly property bool wifiConnected: {
    var networks = wifiDevice && wifiDevice.networks ? wifiDevice.networks.values : [];
    for (var i = 0; i < networks.length; i++)
      if (networks[i] && networks[i].connected)
        return true;
    return false;
  }
  readonly property string netLabel: !Networking.wifiEnabled ? "OFF" : (wifiConnected ? "WLAN" : "SRCH")

  readonly property var sink: Pipewire.ready ? Pipewire.defaultAudioSink : null
  readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
  readonly property bool muted: sink && sink.audio ? sink.audio.muted : false

  PwObjectTracker {
    objects: root.sink ? [root.sink] : []
  }

  readonly property bool hasBattery: !!UPower.displayDevice && UPower.displayDevice.isPresent === true
  readonly property int batteryPercent: hasBattery ? Math.round((UPower.displayDevice.percentage || 0) * 100) : 0

  implicitWidth: module.implicitWidth
  implicitHeight: module.implicitHeight
  width: implicitWidth
  height: implicitHeight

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
        label: "NET"
        value: root.netLabel
        valueColor: Networking.wifiEnabled ? Colors.surfaceText : Colors.disabledText
      }

      Rectangle {
        width: 1
        height: 12
        color: Colors.surfaceContainerHigh
      }

      StatText {
        label: "VOL"
        value: root.muted ? "—" : String(Math.round(root.volume * 100))
        valueColor: root.muted ? Colors.error : Colors.surfaceText
      }

      Rectangle {
        visible: root.hasBattery
        width: 1
        height: 12
        color: Colors.surfaceContainerHigh
      }

      StatText {
        visible: root.hasBattery
        label: "BAT"
        value: String(root.batteryPercent)
      }

      SegMeter {
        visible: root.hasBattery
        width: 26
        value: root.batteryPercent
        cellCount: Tokens.meterBarBatteryCells
        cellHeight: Tokens.meterBarBatteryCellHeight
      }
    }

    // Vertical bar: stacked value/label pairs instead of "LABEL value"; battery meter dropped, percentage alone carries it.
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
          text: root.netLabel
          color: Networking.wifiEnabled ? Colors.surfaceText : Colors.disabledText
          size: NText.Size.LabelXs
        }
        NText {
          tracking: true
          width: 24
          fitWidth: true
          horizontalAlignment: Text.AlignHCenter
          text: "NET"
          color: Colors.labelText
          font.pixelSize: Tokens.labelXsSize - 1
          font.letterSpacing: Tokens.labelXsSize * Tokens.labelXsTracking
        }
      }

      Rectangle {
        width: 24
        height: 1
        color: Colors.surfaceContainerHigh
      }

      Column {
        width: 24
        NText {
          tracking: true
          width: 24
          fitWidth: true
          horizontalAlignment: Text.AlignHCenter
          text: root.muted ? "—" : String(Math.round(root.volume * 100))
          color: root.muted ? Colors.error : Colors.surfaceText
          size: NText.Size.LabelXs
        }
        NText {
          tracking: true
          width: 24
          fitWidth: true
          horizontalAlignment: Text.AlignHCenter
          text: "VOL"
          color: Colors.labelText
          font.pixelSize: Tokens.labelXsSize - 1
          font.letterSpacing: Tokens.labelXsSize * Tokens.labelXsTracking
        }
      }

      Rectangle {
        visible: root.hasBattery
        width: 24
        height: 1
        color: Colors.surfaceContainerHigh
      }

      Column {
        visible: root.hasBattery
        width: 24
        NText {
          tracking: true
          width: 24
          fitWidth: true
          horizontalAlignment: Text.AlignHCenter
          text: String(root.batteryPercent)
          color: Colors.surfaceText
          size: NText.Size.LabelXs
        }
        NText {
          tracking: true
          width: 24
          fitWidth: true
          horizontalAlignment: Text.AlignHCenter
          text: "BAT"
          color: Colors.labelText
          font.pixelSize: Tokens.labelXsSize - 1
          font.letterSpacing: Tokens.labelXsSize * Tokens.labelXsTracking
        }
      }
    }
  }

  HoverHandler {
    cursorShape: Qt.PointingHandCursor
  }

  TapHandler {
    onTapped: {
      var pos = root.mapToItem(null, 0, 0);
      Popups.openFrom("controlCenter", root.screen, pos.x, pos.y, root.width, root.height);
    }
  }

  // Scroll adjusts volume by the same step as Sound.qml.
  WheelHandler {
    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
    onWheel: function (event) {
      // Touchpad scroll-end events carry a zero delta; not a step down.
      if (event.angleDelta.y === 0)
        return;
      if (!root.sink || !root.sink.audio)
        return;
      var step = Settings.data.audio.step;
      var maxVolume = Settings.data.audio.volumeOverdrive ? 1.5 : 1;
      var next = Math.max(0, Math.min(maxVolume, root.volume + (event.angleDelta.y > 0 ? step : -step)));
      root.sink.audio.volume = next;
      if (root.sink.audio.muted && next > 0)
        root.sink.audio.muted = false;
    }
  }
}
