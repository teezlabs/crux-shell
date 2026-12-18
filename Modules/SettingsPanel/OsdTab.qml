import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Volume OSD placement and duration.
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
        checked: Settings.data.osd.enabled
        onToggled: checked => Settings.data.osd.enabled = checked
      }
    }

    SettingRow {
      label: "Position"

      NSegmented {
        model: ["top", "center", "bottom"]
        currentKey: Settings.data.osd.position
        tileWidth: 70
        onSelected: key => Settings.data.osd.position = key
      }
    }

    SettingRow {
      label: "Duration"

      NValueSlider {
        from: 500
        to: 3000
        stepSize: 100
        value: Settings.data.osd.durationMs
        sliderWidth: 160
        readoutText: Settings.data.osd.durationMs + " ms"
        onMoved: value => Settings.data.osd.durationMs = value
      }
    }

    SettingRow {
      label: "Background opacity"
      NValueSlider {
        from: 0.4
        to: 1
        stepSize: 0.02
        value: Settings.data.osd.backgroundOpacity
        sliderWidth: 160
        readoutText: Math.round(Settings.data.osd.backgroundOpacity * 100) + "%"
        onMoved: value => Settings.data.osd.backgroundOpacity = value
      }
    }
  }

  SettingsSection {
    title: "Show it on"
    description: "With none on, every monitor shows it."

    RowLayout {
      spacing: 6

      NMultiSelect {
        model: Quickshell.screens.map(s => s.name)
        selected: Settings.data.osd.monitors
        emptyMeansAll: true
        onChanged: selection => Settings.data.osd.monitors = selection
      }
    }
  }
  }
}
