import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Which edge the bar sits on, and its size and spacing.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: 20

    SettingsSection {
      title: "Position"
      description: "Which screen edge the bar sits on."

      NSegmented {
        model: ["top", "bottom", "left", "right"]
        currentKey: Settings.data.bar.position
        tileWidth: 80
        tileHeight: 30
        onSelected: key => Settings.data.bar.position = key
      }
    }

    SettingsSection {
      title: "Sizing"
      description: "Spacing, padding, and thickness of the bar and its modules."

      RowLayout {
        spacing: 10

        NText {
          text: "Density presets:"
          color: Colors.labelText
          size: NText.Size.Caption
        }

        Repeater {
          model: [
            {
              "label": "Comfortable",
              "thickness": 32,
              "widgetSpacing": 6,
              "contentPadding": 2
            },
            {
              "label": "Compact",
              "thickness": 26,
              "widgetSpacing": 4,
              "contentPadding": 1
            }
          ]
          delegate: Item {
            id: densityTile
            required property var modelData
            Layout.preferredWidth: densityLabel.implicitWidth + 20
            height: 26

            Chamfer {
              anchors.fill: parent
              chamferSize: Tokens.chamferIcon
              cutTopRight: true
              cutBottomLeft: true
              fillColor: densityHover.hovered ? Colors.surfaceContainerHigh : Colors.surfaceContainer
              strokeColor: Colors.outline
              strokeWidth: Tokens.borderModule
            }

            NText {
              tracking: true
              id: densityLabel
              anchors.centerIn: parent
              text: densityTile.modelData.label
              color: Colors.surfaceText
              size: NText.Size.LabelXs
            }

            HoverHandler {
              id: densityHover
              cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
              onTapped: {
                Settings.data.bar.thickness = densityTile.modelData.thickness;
                Settings.data.bar.widgetSpacing = densityTile.modelData.widgetSpacing;
                Settings.data.bar.contentPadding = densityTile.modelData.contentPadding;
              }
            }
          }
        }
      }

      SettingRow {
        label: "Widget spacing"
        NValueSlider {
          from: 0
          to: 24
          stepSize: 1
          value: Settings.data.bar.widgetSpacing
          sliderWidth: 200
          readoutWidth: 34
          readoutText: Settings.data.bar.widgetSpacing + "px"
          onMoved: value => Settings.data.bar.widgetSpacing = Math.round(value)
        }
      }

      SettingRow {
        label: "Content padding"
        NValueSlider {
          from: 0
          to: 24
          stepSize: 1
          value: Settings.data.bar.contentPadding
          sliderWidth: 200
          readoutWidth: 34
          readoutText: Settings.data.bar.contentPadding + "px"
          onMoved: value => Settings.data.bar.contentPadding = Math.round(value)
        }
      }

      SettingRow {
        label: "Thickness"
        NValueSlider {
          from: 24
          to: 80
          stepSize: 1
          value: Settings.data.bar.thickness
          sliderWidth: 200
          readoutWidth: 34
          readoutText: Settings.data.bar.thickness + "px"
          onMoved: value => Settings.data.bar.thickness = Math.round(value)
        }
      }

      SettingRow {
        label: "Group sections"
        NToggle {
          checked: Settings.data.bar.groupSections
          onToggled: checked => Settings.data.bar.groupSections = checked
        }
        NText {
          text: "One surface per section with hairline splits, instead of an outline around every widget"
          color: Colors.labelText
          size: NText.Size.Caption
        }
      }

      SettingRow {
        label: "Floating"
        NToggle {
          checked: Settings.data.bar.floating
          onToggled: checked => Settings.data.bar.floating = checked
        }
        NText {
          text: "Off = a real bar flush with the screen edge, ignoring the gap below"
          color: Colors.labelText
          size: NText.Size.Caption
        }
      }

      SettingRow {
        label: "Floating gap"
        enabled: Settings.data.bar.floating
        opacity: enabled ? 1 : 0.4
        NValueSlider {
          from: 0
          to: 24
          stepSize: 1
          value: Settings.data.bar.floatMargin
          sliderWidth: 200
          readoutWidth: 34
          readoutText: Settings.data.bar.floatMargin + "px"
          onMoved: value => Settings.data.bar.floatMargin = Math.round(value)
        }
      }
    }
  }
}
