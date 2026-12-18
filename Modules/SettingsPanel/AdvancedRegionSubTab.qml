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
    description: "For the bar clock and weather. The lock screen has its own clock format."

    SettingRow {
      label: "Time format"

      FlatTextInput {
        id: barClockInput
        Layout.preferredWidth: 160
        height: 28
        text: Settings.data.ui.clockFormat
        onEditingFinished: Settings.data.ui.clockFormat = text
      }

      NText {
        text: "Qt date/time format, e.g. HH:mm or h:mm AP"
        color: Colors.labelText
        size: NText.Size.Caption
      }
    }

    SettingRow {
      label: "Date format"

      FlatTextInput {
        id: barDateInput
        Layout.preferredWidth: 160
        height: 28
        text: Settings.data.ui.dateFormat
        onEditingFinished: Settings.data.ui.dateFormat = text
      }

      NText {
        text: "Shown uppercased, e.g. WED 25 AUG"
        color: Colors.labelText
        size: NText.Size.Caption
      }
    }

    SettingRow {
      label: "Temperature unit"

      NSegmented {
        model: [{
            "key": "fahrenheit",
            "label": "°F"
          }, {
            "key": "celsius",
            "label": "°C"
          }]
        currentKey: Settings.data.controlCenter.tempUnit
        tileWidth: 56
        uppercase: false
        onSelected: key => Settings.data.controlCenter.tempUnit = key
      }
    }
  }
  }
}
