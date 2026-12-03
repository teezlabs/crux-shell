import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// The desktop clock card.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: 20

    SettingsSection {
      title: "Clock"
      description: "Big digits with a date line under them."

      SettingRow {
        label: "Show"
        NToggle {
          checked: Settings.data.desktopWidgets.clockEnabled
          onToggled: checked => Settings.data.desktopWidgets.clockEnabled = checked
        }
      }
      SettingRow {
        label: "Card background"
        description: "Off draws the digits straight on the wallpaper"
        NToggle {
          checked: Settings.data.desktopWidgets.clockCard
          onToggled: checked => Settings.data.desktopWidgets.clockCard = checked
        }
      }
      SettingRow {
        label: "Time format"
        description: "Qt format: HH:mm, HH:mm:ss, h:mm AP"
        NTextInput {
          Layout.preferredWidth: 180
          height: 28
          text: Settings.data.desktopWidgets.clockFormat
          onEditingFinished: Settings.data.desktopWidgets.clockFormat = text.trim() !== "" ? text : "HH:mm"
        }
      }
      SettingRow {
        label: "Date format"
        description: "Leave empty to hide the date"
        NTextInput {
          Layout.preferredWidth: 180
          height: 28
          text: Settings.data.desktopWidgets.clockDateFormat
          onEditingFinished: Settings.data.desktopWidgets.clockDateFormat = text
        }
      }
      SettingRow {
        label: "Monitor"
        DesktopCardScreenPicker {
          key: "clock"
        }
      }
      SettingRow {
        label: "Position"
        DesktopCardReset {
          key: "clock"
        }
      }
    }
  }
}
