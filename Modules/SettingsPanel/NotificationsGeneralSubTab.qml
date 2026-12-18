import QtQuick
import QtQuick.Layouts
import Quickshell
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
      label: "Enabled"
      FlatToggle {
        checked: Settings.data.notifications.enabled
        onToggled: checked => Settings.data.notifications.enabled = checked
      }
      NText {
        text: "History keeps working when this is off"
        color: Colors.labelText
        size: NText.Size.Caption
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }

    SettingRow {
      label: "Do not disturb"
      FlatToggle {
        checked: Settings.data.notifications.doNotDisturb
        onToggled: checked => Settings.data.notifications.doNotDisturb = checked
      }
      NText {
        text: "Silence popups for now"
        color: Colors.labelText
        size: NText.Size.Caption
      }
    }

    SettingRow {
      label: "Max visible"
      NValueSlider {
        from: 1
        to: 8
        stepSize: 1
        value: Settings.data.notifications.maxVisible
        sliderWidth: 140
        readoutText: Settings.data.notifications.maxVisible + " at once"
        onMoved: value => Settings.data.notifications.maxVisible = value
      }
    }
  }

  SettingsSection {
    title: "Position"

    NSegmented {
      model: [
        {
          "key": "top_left",
          "label": "Top left"
        },
        {
          "key": "top_right",
          "label": "Top right"
        },
        {
          "key": "bottom_left",
          "label": "Bottom left"
        },
        {
          "key": "bottom_right",
          "label": "Bottom right"
        }
      ]
      currentKey: Settings.data.notifications.position
      tileWidth: 96
      onSelected: key => Settings.data.notifications.position = key
    }
  }

    SettingsSection {
      title: "Card"

      SettingRow {
        label: "Background opacity"
        NValueSlider {
          from: 0.4
          to: 1
          stepSize: 0.02
          value: Settings.data.notifications.backgroundOpacity
          sliderWidth: 140
          readoutText: Math.round(Settings.data.notifications.backgroundOpacity * 100) + "%"
          onMoved: value => Settings.data.notifications.backgroundOpacity = value
        }
      }
    }

    SettingsSection {
      title: "Show popups on"
      description: "With none on, every monitor shows them."

      RowLayout {
        spacing: 6

        NMultiSelect {
          model: Quickshell.screens.map(s => s.name)
          selected: Settings.data.notifications.monitors
          emptyMeansAll: true
          onChanged: selection => Settings.data.notifications.monitors = selection
        }
      }
    }

    Item {
      Layout.fillHeight: true
    }
  }
}
