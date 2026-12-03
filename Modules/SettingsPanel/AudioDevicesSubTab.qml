import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Default output and input devices.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  readonly property var sink: Pipewire.ready ? Pipewire.defaultAudioSink : null
  readonly property var source: Pipewire.ready ? Pipewire.defaultAudioSource : null
  readonly property var allSinks: {
    if (!Pipewire.ready || !Pipewire.nodes)
      return [];
    return Pipewire.nodes.values.filter(function (n) {
      return n && n.isSink && !n.isStream;
    });
  }
  // A source is any non-stream, non-sink node with audio; Pipewire has no isSource flag.
  readonly property var allSources: {
    if (!Pipewire.ready || !Pipewire.nodes)
      return [];
    return Pipewire.nodes.values.filter(function (n) {
      return n && !n.isSink && !n.isStream && n.audio;
    });
  }

  PwObjectTracker {
    objects: root.sink ? [root.sink] : []
  }
  PwObjectTracker {
    objects: root.source ? [root.source] : []
  }

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: 20

  SettingsSection {
    title: "Output devices"
    description: "Pick which speaker or headset gets audio by default."

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 4

      Repeater {
        model: root.allSinks

        delegate: Rectangle {
          id: sinkRow
          required property var modelData
          Layout.fillWidth: true
          height: 34
          readonly property bool isDefault: root.sink && modelData.id === root.sink.id
          color: sinkRow.isDefault ? Colors.primaryContainer : (hoverSink.hovered ? Colors.surfaceContainerHigh : "transparent")

          RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8

            Text {
              text: sinkRow.isDefault ? "●" : "○"
              color: sinkRow.isDefault ? Colors.primary : Colors.labelText
              font.pixelSize: Tokens.bodySize
            }

            NText {
              text: sinkRow.modelData.description || sinkRow.modelData.name || ""
              color: sinkRow.isDefault ? Colors.primaryContainerText : Colors.surfaceText
              size: NText.Size.BodySm
              elide: Text.ElideRight
              Layout.fillWidth: true
            }

            NText {
              visible: sinkRow.modelData.audio
              text: sinkRow.modelData.audio ? Math.round(sinkRow.modelData.audio.volume * 100) + "%" : ""
              color: Colors.labelText
              size: NText.Size.BodySm
            }
          }

          HoverHandler {
            id: hoverSink
            cursorShape: Qt.PointingHandCursor
          }

          TapHandler {
            onTapped: Pipewire.preferredDefaultAudioSink = sinkRow.modelData
          }
        }
      }

      NText {
        visible: root.allSinks.length === 0
        text: "No output devices found."
        color: Colors.labelText
        size: NText.Size.BodySm
      }
    }
  }

  SettingsSection {
    title: "Input devices"
    description: "Pick which microphone is used by default."

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 4

      Repeater {
        model: root.allSources

        delegate: Rectangle {
          id: sourceRow
          required property var modelData
          Layout.fillWidth: true
          height: 34
          readonly property bool isDefault: root.source && modelData.id === root.source.id
          color: sourceRow.isDefault ? Colors.primaryContainer : (hoverSource.hovered ? Colors.surfaceContainerHigh : "transparent")

          RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8

            Text {
              text: sourceRow.isDefault ? "●" : "○"
              color: sourceRow.isDefault ? Colors.primary : Colors.labelText
              font.pixelSize: Tokens.bodySize
            }

            NText {
              text: sourceRow.modelData.description || sourceRow.modelData.name || ""
              color: sourceRow.isDefault ? Colors.primaryContainerText : Colors.surfaceText
              size: NText.Size.BodySm
              elide: Text.ElideRight
              Layout.fillWidth: true
            }

            NText {
              visible: sourceRow.modelData.audio
              text: sourceRow.modelData.audio ? Math.round(sourceRow.modelData.audio.volume * 100) + "%" : ""
              color: Colors.labelText
              size: NText.Size.BodySm
            }
          }

          HoverHandler {
            id: hoverSource
            cursorShape: Qt.PointingHandCursor
          }

          TapHandler {
            onTapped: Pipewire.preferredDefaultAudioSource = sourceRow.modelData
          }
        }
      }

      NText {
        visible: root.allSources.length === 0
        text: "No input devices found."
        color: Colors.labelText
        size: NText.Size.BodySm
      }
    }
  }
  }
}
