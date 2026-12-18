import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets
import qs.Services

// Picker grid, auto-cycle, transition and the Wallhaven API key.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  property var files: []

  function rescan() {
    listProc.command = ["find", Settings.data.wallpaper.directory, "-maxdepth", "1", "-type", "f", "(", "-iname", "*.jpg", "-o", "-iname", "*.jpeg", "-o", "-iname", "*.png", "-o", "-iname", "*.webp", ")"];
    listProc.running = true;
  }

  Component.onCompleted: rescan()

  Process {
    id: listProc
    stdout: StdioCollector {
      id: listCollector
      waitForEnd: true
    }
    onExited: exitCode => {
      var lines = listCollector.text.split("\n").filter(l => l.length > 0);
      lines.sort();
      root.files = lines;
    }
  }

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

    SettingsSection {
      description: "Current: " + (Settings.data.wallpaper.path || "(none set)")

      ColumnLayout {
        id: wallpapersCol
        Layout.fillWidth: true
        spacing: 10

        RowLayout {
          Layout.fillWidth: true
          spacing: 10

          FlatTextInput {
            id: dirInput
            Layout.fillWidth: true
            height: 28
            text: Settings.data.wallpaper.directory
            onEditingFinished: {
            Settings.data.wallpaper.directory = text;
            root.rescan();
            }
          }

          NText {
            text: root.files.length + " found"
            color: Colors.labelText
            size: NText.Size.Caption
          }
        }

        // Columns from the enclosing column's width (the grid's own would loop), so the grid never overflows the card.
        GridLayout {
          id: thumbGrid
          Layout.fillWidth: true
          rowSpacing: 8
          columnSpacing: 8

          readonly property int minCell: 130
          readonly property real available: wallpapersCol.width
          columns: Math.max(1, Math.floor((available + columnSpacing) / (minCell + columnSpacing)))
          // Cells share the row evenly rather than leaving a ragged gap.
          readonly property real cellWidth: columns > 0 ? (available - columnSpacing * (columns - 1)) / columns : minCell
          readonly property real cellHeight: Math.round(cellWidth * 74 / 130)

          Repeater {
            model: root.files

            delegate: Item {
              id: thumb
              required property string modelData
              readonly property bool isCurrent: Settings.data.wallpaper.path === modelData
              Layout.preferredWidth: thumbGrid.cellWidth
              Layout.preferredHeight: thumbGrid.cellHeight

              Chamfer {
                anchors.fill: parent
                chamferSize: Tokens.chamferIcon
                cutTopRight: true
                cutBottomLeft: true
                fillColor: Colors.flatFill
                strokeColor: thumb.isCurrent ? Colors.primary : (thumbHover.hovered ? Colors.alpha(Colors.primary, 0.5) : "transparent")
                strokeWidth: thumb.isCurrent ? 2 : Tokens.borderModule
              }

              Image {
                anchors.fill: parent
                anchors.margins: thumb.isCurrent ? 2 : 1
                source: "file://" + thumb.modelData
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                // Every tab loads at boot, so an uncapped decode keeps the whole folder at full size in RAM; 0 would mean uncapped.
                sourceSize: Qt.size(Math.ceil(Math.max(thumbGrid.cellWidth, thumbGrid.minCell)), Math.ceil(Math.max(thumbGrid.cellHeight, thumbGrid.minCell * 74 / 130)))
              }

              HoverHandler {
                id: thumbHover
                cursorShape: Qt.PointingHandCursor
              }
              TapHandler {
                onTapped: {
                  Settings.data.wallpaper.path = thumb.modelData;
                  if (Settings.data.wallpaper.autoTheme)
                    Matugen.generateFrom(thumb.modelData);
                }
              }
            }
          }
        }

        NText {
          visible: root.files.length === 0
          text: "No images found in this directory."
          color: Colors.labelText
          size: NText.Size.BodySm
        }
      }

      SettingRow {
        label: "Close on select"
        FlatToggle {
          checked: Settings.data.wallpaper.closeOnSelect
          onToggled: checked => Settings.data.wallpaper.closeOnSelect = checked
        }
        NText {
          text: "Dismiss the browser (SUPER+W) once a wallpaper is applied"
          color: Colors.labelText
          size: NText.Size.Caption
        }
      }
    }

    SettingsSection {
      title: "Change automatically"

      SettingRow {
        label: "Auto-cycle"
        FlatToggle {
          checked: Settings.data.wallpaper.autoCycle
          onToggled: checked => Settings.data.wallpaper.autoCycle = checked
        }
        NText {
          text: "Pick a new wallpaper automatically"
          color: Colors.labelText
          size: NText.Size.Caption
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        opacity: Settings.data.wallpaper.autoCycle ? 1 : 0.4
        enabled: Settings.data.wallpaper.autoCycle

        RowLayout {
          Layout.fillWidth: true
          NText {
            tracking: true
            text: "CYCLE INTERVAL"
            color: Colors.labelText
            size: NText.Size.LabelXs
            Layout.fillWidth: true
          }
          NText {
            text: Settings.data.wallpaper.autoCycleMinutes + " min"
            color: Colors.surfaceText
            size: NText.Size.BodySm
          }
        }

        FlatSlider {
          Layout.fillWidth: true
          from: 1
          to: 240
          stepSize: 1
          value: Settings.data.wallpaper.autoCycleMinutes
          onMoved: value => Settings.data.wallpaper.autoCycleMinutes = Math.round(value)
        }
      }

      RowLayout {
        Layout.fillWidth: true
        spacing: 4
        opacity: Settings.data.wallpaper.autoCycle ? 1 : 0.4
        enabled: Settings.data.wallpaper.autoCycle

        NText {
          tracking: true
          text: "ORDER"
          color: Colors.labelText
          size: NText.Size.LabelXs
        }

        Item {
          Layout.fillWidth: true
        }

        Repeater {
          model: [
            {
              "mode": "random",
              "label": "Random"
            },
            {
              "mode": "sequential",
              "label": "Sequential"
            }
          ]

          delegate: Item {
            id: orderPill
            required property var modelData
            readonly property bool selected: Settings.data.wallpaper.autoCycleMode === modelData.mode
            width: orderLabel.implicitWidth + 20
            height: 26

            Chamfer {
              anchors.fill: parent
              chamferSize: Tokens.chamferIcon
              cutTopRight: true
              cutBottomLeft: true
              fillColor: orderPill.selected ? Colors.flatActive : Colors.flatFill
            }

            NText {
              tracking: true
              id: orderLabel
              anchors.centerIn: parent
              text: orderPill.modelData.label
              color: orderPill.selected ? Colors.primary : Colors.surfaceText
              size: NText.Size.LabelXs
            }

            HoverHandler {
              cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
              onTapped: Settings.data.wallpaper.autoCycleMode = orderPill.modelData.mode
            }
          }
        }
      }
    }

    SettingsSection {
      title: "Transition"
      description: "Pick more than one to get a random one each time."

      Flow {
        Layout.fillWidth: true
        spacing: 4

        NMultiSelect {
          model: [
            {
              "key": "fade",
              "label": "Fade"
            },
            {
              "key": "wipe",
              "label": "Wipe"
            },
            {
              "key": "disc",
              "label": "Disc"
            },
            {
              "key": "stripes",
              "label": "Stripes"
            },
            {
              "key": "pixelate",
              "label": "Pixelate"
            },
            {
              "key": "honeycomb",
              "label": "Honeycomb"
            }
          ]
          selected: Settings.data.wallpaper.transitionType
          minSelected: 1
          uppercase: false
          onChanged: selection => Settings.data.wallpaper.transitionType = selection
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 4

        RowLayout {
          Layout.fillWidth: true
          NText {
            tracking: true
            text: "DURATION"
            color: Colors.labelText
            size: NText.Size.LabelXs
            Layout.fillWidth: true
          }
          NText {
            text: Settings.data.wallpaper.transitionDuration + " ms"
            color: Colors.surfaceText
            size: NText.Size.BodySm
          }
        }

        FlatSlider {
          Layout.fillWidth: true
          from: 200
          to: 2000
          stepSize: 50
          value: Settings.data.wallpaper.transitionDuration
          onMoved: value => Settings.data.wallpaper.transitionDuration = Math.round(value)
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 4

        RowLayout {
          Layout.fillWidth: true
          NText {
            tracking: true
            text: "EDGE SMOOTHNESS"
            color: Colors.labelText
            size: NText.Size.LabelXs
            Layout.fillWidth: true
          }
          NText {
            text: Settings.data.wallpaper.transitionEdgeSmoothness.toFixed(2)
            color: Colors.surfaceText
            size: NText.Size.BodySm
          }
        }

        FlatSlider {
          Layout.fillWidth: true
          from: 0
          to: 0.3
          stepSize: 0.01
          value: Settings.data.wallpaper.transitionEdgeSmoothness
          onMoved: value => Settings.data.wallpaper.transitionEdgeSmoothness = value
        }
      }
    }

    SettingsSection {
      title: "Wallhaven"
      description: "For searching Wallhaven in the wallpaper browser. Only needed for NSFW results and your account settings."

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        NText {
          tracking: true
          text: "API KEY"
          color: Colors.labelText
          size: NText.Size.LabelXs
        }
        Item {
          Layout.fillWidth: true
          height: 28
          Chamfer {
            anchors.fill: parent
            chamferSize: Tokens.chamferIcon
            cutTopRight: true
            cutBottomLeft: true
            fillColor: Colors.flatFill
            strokeColor: whApiKeyInput.activeFocus ? Colors.primary : "transparent"
            strokeWidth: Tokens.borderModule
          }
          TextInput {
            id: whApiKeyInput
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: Text.AlignVCenter
            text: Settings.data.wallpaper.wallhavenApiKey
            echoMode: activeFocus ? TextInput.Normal : TextInput.Password
            color: Colors.surfaceText
            font.family: Tokens.fontFamily
            font.pixelSize: Tokens.bodySmSize
            selectByMouse: true
            onEditingFinished: Settings.data.wallpaper.wallhavenApiKey = text

            NText {
              anchors.verticalCenter: parent.verticalCenter
              visible: parent.text === "" && !parent.activeFocus
              text: "wallhaven.cc/settings/account"
              color: Colors.labelText
              size: NText.Size.BodySm
            }
          }
        }
      }
    }
  }
}
