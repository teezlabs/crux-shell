import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs.Commons
import qs.Modules.ControlCenter
import qs.Widgets

// A volume slider for every app playing sound; an app with several streams gets one.
NetSection {
  id: root

  readonly property var streams: Pipewire.ready && Pipewire.nodes ? Pipewire.nodes.values.filter(n => n && n.type === PwNodeType.AudioOutStream) : []
  // [{name, nodes}] in the order the apps started playing.
  readonly property var apps: {
    const out = [];
    for (const n of root.streams) {
      const name = (n.properties && n.properties["application.name"]) || n.description || n.name;
      const app = out.find(a => a.name === name);
      if (app)
        app.nodes.push(n);
      else
        out.push({
          "name": name,
          "nodes": [n]
        });
    }
    return out;
  }

  label: "APPS"
  visible: root.apps.length > 0

  PwObjectTracker {
    objects: root.streams
  }

  Repeater {
    model: root.apps

    delegate: ColumnLayout {
      id: row
      required property var modelData
      readonly property var audio: modelData.nodes[0].audio
      readonly property bool muted: !!row.audio && row.audio.muted
      readonly property real pct: row.audio && !row.muted ? row.audio.volume * 100 : 0

      function each(change: var): void {
        for (const n of row.modelData.nodes) {
          if (n && n.audio)
            change(n.audio);
        }
      }

      Layout.fillWidth: true
      Layout.leftMargin: Tokens.spaceXs
      spacing: 0

      NText {
        Layout.fillWidth: true
        text: row.modelData.name
        size: NText.Size.Caption
        color: Colors.surfaceTextMuted
        elide: Text.ElideRight
      }

      RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spaceMd

        CcIconButton {
          size: 32
          symbol: row.muted ? "volume_off" : "volume_up"
          tooltip: row.muted ? "Unmute" : "Mute"
          tone: row.muted ? "error" : ""
          onTapped: {
            const mute = !row.muted;
            row.each(a => a.muted = mute);
          }
        }
        NSlider {
          to: 100
          Layout.fillWidth: true
          value: row.pct
          onMoved: pct => row.each(a => {
              a.volume = pct / 100;
              if (pct > 0)
                a.muted = false;
            })
        }
        NText {
          Layout.preferredWidth: 40
          Layout.minimumWidth: 40
          Layout.maximumWidth: 40
          horizontalAlignment: Text.AlignRight
          text: Math.round(row.pct) + "%"
          size: NText.Size.Caption
          color: Colors.surfaceTextMuted
          font.features: {
            "tnum": 1
          }
        }
      }
    }
  }
}
