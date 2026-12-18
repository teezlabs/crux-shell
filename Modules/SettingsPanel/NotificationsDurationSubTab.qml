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
    description: "How long popups stay. Some apps ask for theirs to stay until dismissed."

    SettingRow {
      label: "Low urgency"
      NValueSlider {
        from: 1
        to: 30
        stepSize: 1
        value: Settings.data.notifications.lowUrgencyDurationSec
        sliderWidth: 160
        readoutText: Settings.data.notifications.lowUrgencyDurationSec + "s"
        onMoved: value => Settings.data.notifications.lowUrgencyDurationSec = value
      }
    }

    SettingRow {
      label: "Normal urgency"
      NValueSlider {
        from: 1
        to: 30
        stepSize: 1
        value: Settings.data.notifications.normalUrgencyDurationSec
        sliderWidth: 160
        readoutText: Settings.data.notifications.normalUrgencyDurationSec + "s"
        onMoved: value => Settings.data.notifications.normalUrgencyDurationSec = value
      }
    }

    SettingRow {
      label: "Critical urgency"
      NValueSlider {
        from: 1
        to: 60
        stepSize: 1
        value: Settings.data.notifications.criticalUrgencyDurationSec
        sliderWidth: 160
        readoutText: Settings.data.notifications.criticalUrgencyDurationSec + "s"
        onMoved: value => Settings.data.notifications.criticalUrgencyDurationSec = value
      }
    }

    SettingRow {
      label: "Respect app timeout"
      FlatToggle {
        checked: Settings.data.notifications.respectAppExpireTimeout
        onToggled: checked => Settings.data.notifications.respectAppExpireTimeout = checked
      }
      NText {
        text: "Use the time an app asks for, when it gives one"
        color: Colors.labelText
        size: NText.Size.Caption
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }
  }

    Item {
      Layout.fillHeight: true
    }
  }
}
