import QtQuick
import qs.Commons
import qs.Widgets

// Returns a card to its default corner and size.
Item {
  id: reset
  required property string key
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
      Settings.data.desktopWidgets[reset.key + "X"] = -1;
      Settings.data.desktopWidgets[reset.key + "Y"] = -1;
      Settings.data.desktopWidgets[reset.key + "Scale"] = 1;
    }
  }
}
