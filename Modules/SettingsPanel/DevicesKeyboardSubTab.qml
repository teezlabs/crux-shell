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
    spacing: 20

    SettingsSection {
      title: "Keyboard"
      description: "Which physical keyboard the KeyboardLayout and LockKeys bar widgets track — auto-detects Hyprland's \"main\" device when left on Auto."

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
              color: kbRow.isSelected ? Colors.primaryContainer : (kbHover.hovered ? Colors.surfaceContainerHigh : "transparent")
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
                color: kbRow.isSelected ? Colors.primaryContainerText : Colors.surfaceText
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
          text: "hyprctl reported no keyboard devices."
          color: Colors.labelText
          size: NText.Size.BodySm
        }
      }
    }

    // -------------------- Lock keys --------------------
    SettingsSection {
      title: "Lock keys"
      description: "Caps/Num Lock come from Hyprland's own device state. Scroll Lock has no data source on this system (no LED sysfs node), so its indicator always shows as unavailable."

      SettingRow {
        label: "Show Caps Lock"
        NToggle {
          checked: Settings.data.lockKeys.showCapsLock
          onToggled: checked => Settings.data.lockKeys.showCapsLock = checked
        }
      }
      SettingRow {
        label: "Show Num Lock"
        NToggle {
          checked: Settings.data.lockKeys.showNumLock
          onToggled: checked => Settings.data.lockKeys.showNumLock = checked
        }
      }
      SettingRow {
        label: "Show Scroll Lock"
        NToggle {
          checked: Settings.data.lockKeys.showScrollLock
          onToggled: checked => Settings.data.lockKeys.showScrollLock = checked
        }
      }
      SettingRow {
        label: "Hide when off"
        NToggle {
          checked: Settings.data.lockKeys.hideWhenOff
          onToggled: checked => Settings.data.lockKeys.hideWhenOff = checked
        }
      }
    }

    SettingsSection {
      title: "Scrolling"
      description: "Applied live via hyprctl — takes effect immediately, no reload needed."

      SettingRow {
        label: "Reverse scrolling"
        NToggle {
          checked: Settings.data.general.reverseScroll
          onToggled: checked => Settings.data.general.reverseScroll = checked
        }
        NText {
          text: "Natural scroll direction (input:natural_scroll)"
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
