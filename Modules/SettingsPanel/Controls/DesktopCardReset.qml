import QtQuick
import qs.Commons
import qs.Widgets

// Returns a card to its default corner and size.
Item {
  id: reset
  required property string key
  property bool isPlugin: false
  width: resetLabel.implicitWidth + 24
  height: 28

  Chamfer {
    anchors.fill: parent
    chamferSize: Tokens.chamferIcon
    cutTopRight: true
    cutBottomLeft: true
    fillColor: resetHover.hovered ? Colors.surfaceContainerHigh : Colors.surfaceContainer
    strokeColor: Colors.outline
    strokeWidth: Tokens.borderModule
  }
  NText {
    id: resetLabel
    anchors.centerIn: parent
    text: "Reset position and size"
    color: Colors.surfaceText
    size: NText.Size.BodySm
  }
  HoverHandler {
    id: resetHover
    cursorShape: Qt.PointingHandCursor
  }
  TapHandler {
    onTapped: {
      DesktopEdit.write(reset.key, reset.isPlugin, "X", -1);
      DesktopEdit.write(reset.key, reset.isPlugin, "Y", -1);
      DesktopEdit.write(reset.key, reset.isPlugin, "Scale", 1);
    }
  }
}
