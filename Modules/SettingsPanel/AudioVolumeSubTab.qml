import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Volume step and overdrive for the bar and hardware keys.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

  SettingsSection {

    SettingRow {
      label: "Scroll step"
      NValueSlider {
        from: 0.01
        to: 0.2
        stepSize: 0.01
        value: Settings.data.audio.step
        sliderWidth: 200
        readoutText: Math.round(Settings.data.audio.step * 100) + "%"
        onMoved: value => Settings.data.audio.step = value
      }
    }

    NText {
      text: "For scrolling and the volume keys"
      color: Colors.labelText
      size: NText.Size.Caption
      wrapMode: Text.WordWrap
      Layout.fillWidth: true
    }

    SettingRow {
      label: "Overdrive"
      FlatToggle {
        checked: Settings.data.audio.volumeOverdrive
        onToggled: checked => Settings.data.audio.volumeOverdrive = checked
      }
      NText {
        text: "Let scrolling and the volume keys go up to 150%"
        color: Colors.labelText
        size: NText.Size.Caption
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }
  }
  }
}
