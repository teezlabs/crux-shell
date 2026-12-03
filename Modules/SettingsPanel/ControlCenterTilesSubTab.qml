import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.ControlCenter
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Which toggle tiles the Control Center shows, and in what order.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: 20

  SettingsSection {
    title: "Toggle tiles"
    description: "The tiles under the shortcut buttons in the Control Center, in reading order."

    CcIdListEditor {
      key: "toggles"
      registry: CcToggleRegistry
      emptyText: "No tiles. The grid is hidden."
    }
  }
  }
}
