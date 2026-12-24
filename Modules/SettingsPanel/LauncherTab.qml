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
    spacing: Tokens.spaceXl * 2

  SettingsSection {
    title: "Launcher"

    SettingRow {
      label: "Fuzzy matching"
      NToggle {
        checked: Settings.data.launcher.fuzzyMatch
        onToggled: checked => Settings.data.launcher.fuzzyMatch = checked
      }
      NText {
        text: "Find apps even when you skip letters"
        color: Colors.hintText
        size: NText.Size.Body
      }
    }

    SettingRow {
      label: "Sort by most used"
      NToggle {
        checked: Settings.data.launcher.sortByMostUsed
        onToggled: checked => Settings.data.launcher.sortByMostUsed = checked
      }
      NText {
        text: "Before you type anything"
        color: Colors.hintText
        size: NText.Size.Body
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
        text: "Type this first to run a command. Leave empty to turn off."
        color: Colors.hintText
        size: NText.Size.Body
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }

    SettingRow {
      label: "File search prefix"

      NTextInput {
        Layout.preferredWidth: 80
        Layout.minimumWidth: 80
        Layout.maximumWidth: 80
        height: 28
        text: Settings.data.launcher.filePrefix
        onEditingFinished: Settings.data.launcher.filePrefix = text
      }

      NText {
        text: "Type this first to find files in your home folder."
        color: Colors.hintText
        size: NText.Size.Body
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
        text: "Type this first to list hosts from ~/.ssh/config."
        color: Colors.hintText
        size: NText.Size.Body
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
        text: "Opens the SSH session"
        color: Colors.hintText
        size: NText.Size.Body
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
        text: "Type this first to search the web or open a link."
        color: Colors.hintText
        size: NText.Size.Body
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
        text: "{} becomes your search"
        color: Colors.hintText
        size: NText.Size.Body
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }
  }

  SettingsSection {
    title: "Clipboard"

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
      text: "Only changes how many are shown. Nothing is deleted."
      color: Colors.hintText
      size: NText.Size.Body
      wrapMode: Text.WordWrap
      Layout.fillWidth: true
    }
  }
  }
}
