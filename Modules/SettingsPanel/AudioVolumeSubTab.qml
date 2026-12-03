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
    spacing: 20

  SettingsSection {
    title: "Volume"
    description: "How much each step changes the volume by."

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
      text: "Per scroll notch on the bar's Status module, and per hardware volume key press."
      color: Colors.labelText
      size: NText.Size.Caption
      wrapMode: Text.WordWrap
      Layout.fillWidth: true
    }

    SettingRow {
      label: "Overdrive"
      NToggle {
        checked: Settings.data.audio.volumeOverdrive
        onToggled: checked => Settings.data.audio.volumeOverdrive = checked
      }
      NText {
        text: "Lets scroll/hardware keys push volume up to 150% — the Sound popup's own slider still caps at 100%."
        color: Colors.labelText
        size: NText.Size.Caption
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }
  }
  }
}
