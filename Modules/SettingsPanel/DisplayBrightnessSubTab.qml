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
    description: "For built-in screens. External monitors aren't supported."

    SettingRow {
      label: "Scroll step"
      NValueSlider {
        from: 1
        to: 20
        stepSize: 1
        value: Settings.data.brightness.step
        sliderWidth: 200
        readoutText: Settings.data.brightness.step + "%"
        onMoved: value => Settings.data.brightness.step = Math.round(value)
      }
    }

    SettingRow {
      label: "Enforce minimum"
      FlatToggle {
        checked: Settings.data.brightness.enforceMinimum
        onToggled: checked => Settings.data.brightness.enforceMinimum = checked
      }
    }

    NText {
      text: "Never let the screen go fully black"
      color: Colors.labelText
      size: NText.Size.Caption
      wrapMode: Text.WordWrap
      Layout.fillWidth: true
    }
  }

    Item {
      Layout.fillHeight: true
    }
  }
}
