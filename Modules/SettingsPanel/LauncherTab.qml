import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Launcher and clipboard history settings.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: 20

  SettingsSection {
    title: "Launcher"
    description: "The app launcher opened with SUPER+A."

    SettingRow {
      label: "Fuzzy matching"
      NToggle {
        checked: Settings.data.launcher.fuzzyMatch
        onToggled: checked => Settings.data.launcher.fuzzyMatch = checked
      }
      NText {
        text: "Off = plain substring search"
        color: Colors.labelText
        size: NText.Size.Caption
      }
    }

    SettingRow {
      label: "Sort by most used"
      NToggle {
        checked: Settings.data.launcher.sortByMostUsed
        onToggled: checked => Settings.data.launcher.sortByMostUsed = checked
      }
      NText {
        text: "Empty-query list only — a real search still sorts by match quality"
        color: Colors.labelText
        size: NText.Size.Caption
      }
    }

    SettingRow {
      label: "Result limit"
      NValueSlider {
        from: 5
        to: 60
        stepSize: 1
        value: Settings.data.launcher.resultLimit
        sliderWidth: 160
        readoutText: Settings.data.launcher.resultLimit
        onMoved: value => Settings.data.launcher.resultLimit = Math.round(value)
      }
    }

    SettingRow {
      label: "Run-command prefix"

      NTextInput {
        id: prefixInput
        Layout.preferredWidth: 80
        height: 28
        text: Settings.data.launcher.execPrefix
        onEditingFinished: Settings.data.launcher.execPrefix = text
      }

      NText {
        text: "Typing this first runs the rest as a shell command (sh -c) instead of searching apps. Empty disables it."
        color: Colors.labelText
        size: NText.Size.Caption
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }

    SettingRow {
      label: "SSH prefix"

      NTextInput {
        Layout.preferredWidth: 80
        Layout.minimumWidth: 80
        Layout.maximumWidth: 80
        height: 28
        text: Settings.data.launcher.sshPrefix
        onEditingFinished: Settings.data.launcher.sshPrefix = text
      }

      NText {
        text: "Typing this first lists hosts from ~/.ssh/config and the homelab list. Enter opens ssh in the terminal below. Empty disables it."
        color: Colors.labelText
        size: NText.Size.Caption
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }

    SettingRow {
      label: "SSH terminal"

      NTextInput {
        Layout.preferredWidth: 160
        Layout.minimumWidth: 160
        Layout.maximumWidth: 160
        height: 28
        text: Settings.data.launcher.sshTerminal
        onEditingFinished: Settings.data.launcher.sshTerminal = text
      }

      NText {
        text: "Command that runs ssh; ssh <host> is added to the end."
        color: Colors.labelText
        size: NText.Size.Caption
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }

    SettingRow {
      label: "Web search prefix"

      NTextInput {
        Layout.preferredWidth: 80
        Layout.minimumWidth: 80
        Layout.maximumWidth: 80
        height: 28
        text: Settings.data.launcher.webPrefix
        onEditingFinished: Settings.data.launcher.webPrefix = text
      }

      NText {
        text: "Typing this first searches the web, or opens a link. Empty disables it."
        color: Colors.labelText
        size: NText.Size.Caption
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }

    SettingRow {
      label: "Search URL"

      NTextInput {
        Layout.preferredWidth: 260
        Layout.minimumWidth: 260
        Layout.maximumWidth: 260
        height: 28
        text: Settings.data.launcher.searchUrl
        onEditingFinished: Settings.data.launcher.searchUrl = text
      }

      NText {
        text: "{} is replaced with the search terms."
        color: Colors.labelText
        size: NText.Size.Caption
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }
  }

  SettingsSection {
    title: "Clipboard"
    description: "The clipboard history popup opened with SUPER+V, backed by cliphist."

    SettingRow {
      label: "History size"
      NValueSlider {
        from: 10
        to: 200
        stepSize: 10
        value: Settings.data.clipboard.historyLimit
        sliderWidth: 160
        readoutText: Settings.data.clipboard.historyLimit + " entries"
        onMoved: value => Settings.data.clipboard.historyLimit = Math.round(value)
      }
    }

    NText {
      text: "Trims how many of cliphist's own entries are shown/kept in the popup — doesn't touch cliphist's own database or run a wipe."
      color: Colors.labelText
      size: NText.Size.Caption
      wrapMode: Text.WordWrap
      Layout.fillWidth: true
    }
  }
  }
}
