import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.ControlCenter
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Which toggle tiles and shortcut buttons the Control Center shows, and in what order.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

  SettingsSection {
    title: "Toggle tiles"
    description: "Laid out as they are in the Control Center."

    CcIdListEditor {
      key: "toggles"
      registry: CcToggleRegistry
      columns: 2
      addText: "Add tile"
    }
  }

  SettingsSection {
    title: "Shortcuts"
    description: "The icon buttons under your name."

    CcIdListEditor {
      key: "shortcuts"
      registry: CcShortcutRegistry
      addText: "Add shortcut"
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
