import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// The desktop now-playing card.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: 20

    SettingsSection {
      title: "Music"
      description: "What's playing, with seek, transport and a visualizer. Hidden while nothing is playing."

      SettingRow {
        label: "Show"
        NToggle {
          checked: Settings.data.desktopWidgets.mediaEnabled
          onToggled: checked => Settings.data.desktopWidgets.mediaEnabled = checked
        }
      }
      SettingRow {
        label: "Card background"
        description: "Off draws it straight on the wallpaper"
        NToggle {
          checked: Settings.data.desktopWidgets.mediaCard
          onToggled: checked => Settings.data.desktopWidgets.mediaCard = checked
        }
      }
      SettingRow {
        label: "Monitor"
        DesktopCardScreenPicker {
          key: "media"
        }
      }
      SettingRow {
        label: "Position"
        DesktopCardReset {
          key: "media"
        }
      }
    }
  }
}
