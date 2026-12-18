import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.ControlCenter
import qs.Modules.SettingsPanel.Controls
import qs.Services
import qs.Widgets

// The Control Center's cards: order, visibility, and the weather, homelab and plugin ones' settings.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

  SettingsSection {
    description: "Drag to reorder. Some cards only show when they have something in them."

    DragTiles {
      Layout.fillWidth: true
      columns: 1
      removable: false
      toggles: true
      items: CcCardRegistry.order.map(id => ({
                                               "label": CcCardRegistry.labels[id],
                                               "symbol": CcCardRegistry.symbols[id],
                                               "fixed": !CcCardRegistry.canHide(id),
                                               "on": CcCardRegistry.hidden.indexOf(id) === -1
                                             }))
      onMoved: (from, target, to) => {
        const list = CcCardRegistry.order.slice();
        list.splice(to, 0, list.splice(from, 1)[0]);
        Settings.data.controlCenter.cardOrder = list;
      }
      onToggled: (index, on) => {
        const id = CcCardRegistry.order[index];
        const rest = Array.from(CcCardRegistry.hidden).filter(h => h !== id);
        Settings.data.controlCenter.hiddenCards = on ? rest : rest.concat([id]);
      }
    }
  }

  SettingsSection {
    title: "Weather"

    SettingRow {
      label: "Show weather"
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
