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
    spacing: 20

  SettingsSection {
    title: "Shortcut buttons"
    description: "The row of icon buttons under your name in the Control Center, left to right."

    CcIdListEditor {
      key: "shortcuts"
      registry: CcShortcutRegistry
      emptyText: "No shortcuts. The row is hidden."
    }

    SettingRow {
      label: "Screenshot command"
      description: "Run through sh -c, so flags work (e.g. \"rishot -c\")"

      NTextInput {
        Layout.preferredWidth: 220
        height: 28
        text: Settings.data.controlCenter.screenshotCommand
        onEditingFinished: Settings.data.controlCenter.screenshotCommand = text
      }
    }
  }
  }
}
