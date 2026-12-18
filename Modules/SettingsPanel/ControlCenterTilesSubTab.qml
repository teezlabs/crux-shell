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
    spacing: Tokens.spaceXl * 2

  SettingsSection {

    CcIdListEditor {
      key: "toggles"
      registry: CcToggleRegistry
      emptyText: "No tiles. The grid is hidden."
    }
  }
  }
}
