import QtQuick
import QtQuick.Controls
import qs.Commons

// Thin scrollbar, always shown while there's more to scroll to. Sets its own implicitWidth (docs/qml-gotchas.md).
ScrollBar {
  id: root

  property real handleWidth: 4
  property bool scrollable: false

  policy: root.scrollable ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
  implicitWidth: root.handleWidth
  padding: 0

  contentItem: Rectangle {
    implicitWidth: root.handleWidth
    implicitHeight: 40
    color: root.pressed ? Colors.primary : Colors.alpha(Colors.surfaceTextMuted, root.hovered ? 0.6 : 0.35)
  }
}
