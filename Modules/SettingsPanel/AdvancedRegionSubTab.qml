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
    spacing: 20

  SettingsSection {
    title: "Region"
    description: "The bar clock's time and date format, and the weather's temperature unit. The lock screen has its own clock format, under Lock & Power → Lock screen."

    SettingRow {
      label: "Time format"

      NTextInput {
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

      NTextInput {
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
