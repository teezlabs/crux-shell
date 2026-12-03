import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// The desktop weather card.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: 20

    SettingsSection {
      title: "Weather"
      description: "Now and the next four days."

      SettingRow {
        label: "Show"
        NToggle {
          checked: Settings.data.desktopWidgets.weatherEnabled
          onToggled: checked => Settings.data.desktopWidgets.weatherEnabled = checked
        }
      }
      SettingRow {
        label: "Card background"
        description: "Off draws it straight on the wallpaper"
        NToggle {
          checked: Settings.data.desktopWidgets.weatherCard
          onToggled: checked => Settings.data.desktopWidgets.weatherCard = checked
        }
      }
      SettingRow {
        label: "Monitor"
        DesktopCardScreenPicker {
          key: "weather"
        }
      }
      SettingRow {
        label: "Position"
        DesktopCardReset {
          key: "weather"
        }
      }
    }
  }
}
