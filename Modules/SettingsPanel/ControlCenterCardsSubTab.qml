import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Services
import qs.Widgets

// The Control Center's weather, homelab and plugin cards.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: 20

  SettingsSection {
    title: "Weather"
    description: "The forecast card shown in the Control Center popup, when weather data is available."

    SettingRow {
      label: "Show weather card"
      NToggle {
        checked: Settings.data.controlCenter.showWeather
        onToggled: checked => Settings.data.controlCenter.showWeather = checked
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

  SettingsSection {
    title: "Homelab"
    description: "Hosts the Control Center pings while it's open. The card is hidden while this list is empty."

    SettingRow {
      label: "Hosts"
      description: "name=address, separated by commas"

      NTextInput {
        Layout.fillWidth: true
        height: 28
        text: Settings.data.homelab.hosts.join(", ")
        placeholderText: "nas=10.0.0.5, pi=raspberrypi.lan"
        onEditingFinished: Settings.data.homelab.hosts = text.split(",").map(h => h.trim()).filter(h => h.indexOf("=") > 0)
      }
    }

    SettingRow {
      label: "Dashboard"
      description: "Opened by DASHBOARD on the card"

      NTextInput {
        Layout.fillWidth: true
        height: 28
        text: Settings.data.homelab.dashboardUrl
        placeholderText: "https://dashboard.lan"
        onEditingFinished: Settings.data.homelab.dashboardUrl = text.trim()
      }
    }
  }

  SettingsSection {
    visible: Plugins.idsFor("controlCenter").length > 0
    title: "Plugins"
    description: "Cards from your plugins, shown above the notifications in the order you turn them on."

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 14

      Repeater {
        model: Plugins.idsFor("controlCenter")

        delegate: SettingRow {
          required property string modelData
          label: Plugins.labelFor(modelData)
          NToggle {
            readonly property int at: Settings.data.controlCenter.plugins.indexOf(modelData)
            checked: at !== -1
            onToggled: checked => checked ? Settings.addCcItem("plugins", modelData) : Settings.removeCcItem("plugins", at)
          }
        }
      }
    }
  }
  }
}
