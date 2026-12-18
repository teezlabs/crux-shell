import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

    SettingsSection {

      SettingRow {
        label: "Hide when 0"
        FlatToggle {
          checked: Settings.data.updates.hideOnZero
          onToggled: checked => Settings.data.updates.hideOnZero = checked
        }
      }

      SettingRow {
        label: "Interval"
        NValueSlider {
          from: 5
          to: 300
          stepSize: 5
          value: Settings.data.updates.intervalMinutes
          sliderWidth: 200
          readoutText: Settings.data.updates.intervalMinutes + " min"
          onMoved: value => Settings.data.updates.intervalMinutes = Math.round(value)
        }
      }
    }

    SettingsSection {
      title: "Commands"
      description: "Leave blank to use yay, or pacman without it."

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 4

        NText {
          tracking: true
          text: "TERMINAL  (\"{}\" = the command to run)"
          color: Colors.labelText
          size: NText.Size.LabelXs
        }
        FlatTextInput {
          Layout.fillWidth: true
          height: 28
          text: Settings.data.updates.terminalCommand
          onEditingFinished: Settings.data.updates.terminalCommand = text
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 4

        NText {
          tracking: true
          text: "COUNT COMMAND"
          color: Colors.labelText
          size: NText.Size.LabelXs
        }
        FlatTextInput {
          Layout.fillWidth: true
          height: 28
          placeholderText: "checkupdates | wc -l"
          text: Settings.data.updates.customCountCmd
          onEditingFinished: Settings.data.updates.customCountCmd = text
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 4

        NText {
          tracking: true
          text: "UPDATE COMMAND"
          color: Colors.labelText
          size: NText.Size.LabelXs
        }
        FlatTextInput {
          Layout.fillWidth: true
          height: 28
          placeholderText: "yay -Syu"
          text: Settings.data.updates.customUpdateCmd
          onEditingFinished: Settings.data.updates.customUpdateCmd = text
        }
      }
    }
  }
}
