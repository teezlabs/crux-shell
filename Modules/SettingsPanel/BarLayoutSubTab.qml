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
    spacing: Tokens.spaceXl * 2

    SettingsSection {
      title: "Position"

      NSegmented {
        model: ["top", "bottom", "left", "right"]
        currentKey: Settings.data.bar.position
        tileWidth: 80
        tileHeight: 30
        onSelected: key => Settings.data.bar.position = key
      }
    }

    SettingsSection {
      title: "Size"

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
              fillColor: densityHover.hovered ? Colors.flatHover : Colors.flatFill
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
        FlatToggle {
          checked: Settings.data.bar.groupSections
          onToggled: checked => Settings.data.bar.groupSections = checked
        }
        NText {
          text: "Share one surface instead of outlining every widget"
          color: Colors.labelText
          size: NText.Size.Caption
        }
      }

      SettingRow {
        label: "Floating"
        FlatToggle {
          checked: Settings.data.bar.floating
          onToggled: checked => Settings.data.bar.floating = checked
        }
        NText {
          text: "Off puts the bar flush with the screen edge"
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
