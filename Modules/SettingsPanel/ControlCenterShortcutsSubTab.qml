import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.ControlCenter
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Which shortcut buttons the Control Center shows, and in what order.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

  SettingsSection {
    description: "The icon buttons under your name, left to right."

    CcIdListEditor {
      key: "shortcuts"
      registry: CcShortcutRegistry
      emptyText: "No shortcuts. The row is hidden."
    }

    SettingRow {
      label: "Screenshot command"
      description: "Flags work, e.g. rishot -c"

      FlatTextInput {
        Layout.preferredWidth: 220
        height: 28
        text: Settings.data.controlCenter.screenshotCommand
        onEditingFinished: Settings.data.controlCenter.screenshotCommand = text
      }
    }
  }
  }
}
