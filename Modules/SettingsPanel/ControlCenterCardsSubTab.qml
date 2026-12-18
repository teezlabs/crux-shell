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
    spacing: Tokens.spaceXl * 2

  SettingsSection {
    title: "Weather"

    SettingRow {
      label: "Show weather card"
      FlatToggle {
        checked: Settings.data.controlCenter.showWeather
        onToggled: checked => Settings.data.controlCenter.showWeather = checked
      }
    }
  }

  SettingsSection {
    title: "Homelab"
    description: "Shows which of these are online. Hidden while the list is empty."

    SettingRow {
      label: "Hosts"
      description: "name=address, separated by commas"

      FlatTextInput {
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

      FlatTextInput {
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

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 14

      Repeater {
        model: Plugins.idsFor("controlCenter")

        delegate: SettingRow {
          required property string modelData
          label: Plugins.labelFor(modelData)
          FlatToggle {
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
