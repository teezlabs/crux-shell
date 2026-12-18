import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Services
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Keyboard device and lock keys for the KeyboardLayout and LockKeys widgets, plus scroll direction.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  // -------------------- Keyboard device --------------------
  readonly property var keyboards: Keyboard.keyboards

  Component.onCompleted: Keyboard.refresh()

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

    SettingsSection {
      title: "Keyboard"
      description: "The one the layout and lock key widgets follow."

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 4

        Repeater {
          model: [{
            "name": "",
            "label": "Auto-detect"
          }].concat(root.keyboards.map(function (k) {
            return {
              "name": k.name,
              "label": k.name + (k.main ? "  (main)" : "")
            };
          }))

          delegate: Item {
            id: kbRow
            required property var modelData
            Layout.fillWidth: true
            height: 30
            readonly property bool isSelected: Settings.data.keyboard.deviceName === kbRow.modelData.name

            Rectangle {
              anchors.fill: parent
              color: kbRow.isSelected ? "transparent" : (kbHover.hovered ? Colors.flatFill : "transparent")
            }

            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: 8
              anchors.rightMargin: 8

              Text {
                text: kbRow.isSelected ? "●" : "○"
                color: kbRow.isSelected ? Colors.primary : Colors.labelText
                font.pixelSize: Tokens.bodySmSize
              }
              NText {
                text: kbRow.modelData.label
                color: kbRow.isSelected ? Colors.primary : Colors.surfaceText
                size: NText.Size.BodySm
                elide: Text.ElideRight
                Layout.fillWidth: true
              }
            }

            HoverHandler {
              id: kbHover
              cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
              onTapped: Settings.data.keyboard.deviceName = kbRow.modelData.name
            }
          }
        }

        NText {
          visible: root.keyboards.length === 0
          text: "No keyboards found."
          color: Colors.labelText
          size: NText.Size.BodySm
        }
      }
    }

    // -------------------- Lock keys --------------------
    SettingsSection {
      title: "Lock keys"
      description: "Shown by the bar's lock keys widget. Scroll Lock can't be read on every system."

      SettingRow {
        label: "Show Caps Lock"
        FlatToggle {
          checked: Settings.data.lockKeys.showCapsLock
          onToggled: checked => Settings.data.lockKeys.showCapsLock = checked
        }
      }
      SettingRow {
        label: "Show Num Lock"
        FlatToggle {
          checked: Settings.data.lockKeys.showNumLock
          onToggled: checked => Settings.data.lockKeys.showNumLock = checked
        }
      }
      SettingRow {
        label: "Show Scroll Lock"
        FlatToggle {
          checked: Settings.data.lockKeys.showScrollLock
          onToggled: checked => Settings.data.lockKeys.showScrollLock = checked
        }
      }
      SettingRow {
        label: "Hide when off"
        FlatToggle {
          checked: Settings.data.lockKeys.hideWhenOff
          onToggled: checked => Settings.data.lockKeys.hideWhenOff = checked
        }
      }
    }

    SettingsSection {
      title: "Scrolling"

      SettingRow {
        label: "Reverse scrolling"
        FlatToggle {
          checked: Settings.data.general.reverseScroll
          onToggled: checked => Settings.data.general.reverseScroll = checked
        }
        NText {
          text: "Content follows your fingers"
          color: Colors.labelText
          size: NText.Size.Caption
        }
      }
    }

    Item {
      Layout.fillHeight: true
    }
  }
}
