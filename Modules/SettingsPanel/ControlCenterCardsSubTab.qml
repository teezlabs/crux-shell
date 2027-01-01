import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.ControlCenter
import qs.Modules.SettingsPanel.Controls
import qs.Services
import qs.Widgets

// The Control Center's cards: order, visibility, style, and the weather setting.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  signal navigate(string tab, string page)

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
                                               "label": CcCardRegistry.labelFor(id),
                                               "symbol": CcCardRegistry.symbolFor(id),
                                               "fixed": !CcCardRegistry.canHide(id),
                                               "options": Plugins.has(CcCardRegistry.pluginOf(id), "settings"),
                                               "on": CcCardRegistry.pluginOf(id) !== "" ? CcCardRegistry.pluginsOn.indexOf(CcCardRegistry.pluginOf(id)) !== -1 : CcCardRegistry.hidden.indexOf(id) === -1
                                             }))
      onOptionsRequested: index => root.navigate("plugins", CcCardRegistry.order[index])
      onMoved: (from, target, to) => {
        const list = CcCardRegistry.order.slice();
        list.splice(to, 0, list.splice(from, 1)[0]);
        Settings.data.controlCenter.cardOrder = list;
      }
      onToggled: (index, on) => CcCardRegistry.setOn(CcCardRegistry.order[index], on)
    }
  }

  SettingsSection {
    title: "Style"

    SettingRow {
      label: "Charts and sliders"
      description: "Also changes the weather, music and system stats popups, and the desktop music card."

      NSegmented {
        model: [{
            "key": "dots",
            "label": "Dots"
          }, {
            "key": "solid",
            "label": "Solid"
          }]
        currentKey: Settings.data.controlCenter.dotted ? "dots" : "solid"
        uppercase: false
        onSelected: key => Settings.data.controlCenter.dotted = key === "dots"
      }
    }
  }

  SettingsSection {
    title: "Weather"

    SettingRow {
      label: "Show weather"
      NToggle {
        checked: Settings.data.controlCenter.showWeather
        onToggled: checked => Settings.data.controlCenter.showWeather = checked
      }
    }
  }
  }
}
