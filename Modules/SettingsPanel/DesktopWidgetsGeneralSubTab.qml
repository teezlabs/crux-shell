import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Master switch, layout editing and grid snapping for the desktop cards.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: 20

    SettingsSection {
      title: "Desktop Widgets"
      description: "Cards drawn on the desktop, below every window. They stay put until you edit the layout: then a grid appears, and you can drag cards around and resize them from the square in their bottom-right corner."

      SettingRow {
        label: "Enabled"
        NToggle {
          checked: Settings.data.desktopWidgets.enabled
          onToggled: checked => Settings.data.desktopWidgets.enabled = checked
        }
      }

      SettingRow {
        label: "Layout"
        description: "Also: qs ipc -c crux call desktopWidgets toggleEdit"
        NButton {
          text: DesktopEdit.active ? "Done editing" : "Edit layout"
          enabled: Settings.data.desktopWidgets.enabled
          onClicked: {
            DesktopEdit.toggle();
            if (DesktopEdit.active)
              Popups.closeAll();
          }
        }
      }

      SettingRow {
        label: "Snap to grid"
        description: "Positions and sizes land on the grid while editing"
        NToggle {
          checked: Settings.data.desktopWidgets.gridSnap
          onToggled: checked => Settings.data.desktopWidgets.gridSnap = checked
        }
      }
    }
  }
}
