import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Services
import qs.Widgets

// The hosts to ping and the dashboard link.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  readonly property var conf: Plugins.config("Homelab")

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

    SettingsSection {
      description: "Shows which of these are online, in the Control Center."

      SettingRow {
        label: "Hosts"
        description: "name=address, separated by commas"

        FlatTextInput {
          Layout.fillWidth: true
          height: 28
          text: (root.conf.hosts || []).join(", ")
          placeholderText: "nas=10.0.0.5, pi=raspberrypi.lan"
          onEditingFinished: Plugins.save("Homelab", {
                                            "hosts": text.split(",").map(h => h.trim()).filter(h => h.indexOf("=") > 0)
                                          })
        }
      }

      SettingRow {
        label: "Dashboard"
        description: "Opened by DASHBOARD on the card"

        FlatTextInput {
          Layout.fillWidth: true
          height: 28
          text: root.conf.dashboardUrl || ""
          placeholderText: "https://dashboard.lan"
          onEditingFinished: Plugins.save("Homelab", {
                                            "dashboardUrl": text.trim()
                                          })
        }
      }
    }
  }
}
