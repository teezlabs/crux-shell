import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Master switch and the placeholder reference, ported from noctalia.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

    SettingsSection {
    description: "Run your own commands when something happens in crux. Set them under Hook commands."

    SettingRow {
      label: "Enable hooks"
      FlatToggle {
        checked: Settings.data.hooks.enabled
        onToggled: value => Settings.data.hooks.enabled = value
      }
    }
  }

  SettingsSection {
    title: "Placeholders"
    description: "Hooks are shell commands run with `sh -lc`. Most support $1-style placeholders: wallpaper changed gets $1 path, $2 screen name, $3 theme (dark/light); color generation gets $1 theme; dark mode toggled gets $1 true/false; screen locked/unlocked get $1 lock/unlock; session action gets the action name appended as a plain argument."
  }

    Item {
      Layout.fillHeight: true
    }
  }
}
