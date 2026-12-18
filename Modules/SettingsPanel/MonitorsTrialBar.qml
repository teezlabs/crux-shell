import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Services
import qs.Widgets

// Keep-or-revert during a Monitors trial, above the page so it stays in view however far that is scrolled.
Item {
  visible: Monitors.trialActive
  implicitHeight: trialRow.implicitHeight + Tokens.spaceMd * 2

  Chamfer {
    anchors.fill: parent
    chamferSize: Tokens.chamferModule
    cutTopRight: true
    cutBottomLeft: true
    fillColor: Colors.alpha(Colors.primary, 0.1)
    strokeColor: Colors.primary
    strokeWidth: Tokens.borderModule
  }
  RowLayout {
    id: trialRow
    anchors.fill: parent
    anchors.margins: Tokens.spaceMd
    anchors.leftMargin: Tokens.spaceLg
    spacing: Tokens.spaceMd

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 0
      NText {
        text: "KEEP THIS DISPLAY LAYOUT?"
        tracking: true
        size: NText.Size.LabelXs
        font.weight: Font.DemiBold
        color: Colors.primary
      }
      NText {
        text: "Going back in " + Monitors.trialRemaining + "s"
        size: NText.Size.BodySm
        color: Colors.surfaceText
      }
    }
    FlatButton {
      text: "Revert"
      onClicked: Monitors.revert()
    }
    FlatButton {
      text: "Keep"
      variant: "accent"
      onClicked: Monitors.keep()
    }
  }
}
