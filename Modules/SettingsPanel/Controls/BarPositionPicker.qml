import QtQuick
import qs.Commons
import qs.Widgets

// The bar's edge, picked from four small pictures of the monitor that follow the floating setting.
Row {
  id: root

  property string current: ""
  property bool portrait: false
  signal selected(string edge)

  readonly property bool floating: Settings.data.bar.floating
  readonly property int screenWidth: root.portrait ? 72 : 128
  readonly property int screenHeight: root.portrait ? 128 : 72

  spacing: Tokens.spaceXl

  Repeater {
    model: ["top", "bottom", "left", "right"]

    delegate: Item {
      id: choice
      required property string modelData
      readonly property bool active: root.current === choice.modelData
      readonly property bool vertical: choice.modelData === "left" || choice.modelData === "right"
      // Where the bar's far side is, so the window beside it can fill the rest.
      readonly property int margin: root.floating ? 4 : 0
      readonly property int thickness: 9
      readonly property int taken: choice.margin + choice.thickness

      implicitWidth: root.screenWidth
      implicitHeight: root.screenHeight + Tokens.spaceMd + label.implicitHeight

      Chamfer {
        id: monitor
        width: root.screenWidth
        height: root.screenHeight
        chamferSize: Tokens.chamferModule
        cutTopRight: true
        cutBottomLeft: true
        fillColor: choice.active ? Colors.flatActive : (hover.hovered ? Colors.flatHover : Colors.flatFill)
        strokeColor: choice.active ? Colors.primary : "transparent"
        strokeWidth: Tokens.borderModule
      }

      // A window, filling what the bar leaves.
      Rectangle {
        readonly property int gap: 5
        x: gap + (choice.modelData === "left" ? choice.taken : 0)
        y: gap + (choice.modelData === "top" ? choice.taken : 0)
        width: root.screenWidth - gap * 2 - (choice.vertical ? choice.taken : 0)
        height: root.screenHeight - gap * 2 - (choice.vertical ? 0 : choice.taken)
        color: Colors.flatFill
      }

      Item {
        id: bar
        x: choice.modelData === "right" ? root.screenWidth - choice.taken : choice.margin
        y: choice.modelData === "bottom" ? root.screenHeight - choice.taken : choice.margin
        width: choice.vertical ? choice.thickness : root.screenWidth - choice.margin * 2
        height: choice.vertical ? root.screenHeight - choice.margin * 2 : choice.thickness

        Chamfer {
          anchors.fill: parent
          // A docked bar still has to follow the picture's own cut corners.
          chamferSize: root.floating ? 3 : Tokens.chamferModule
          cutTopRight: root.floating || choice.modelData === "top" || choice.modelData === "right"
          cutBottomLeft: root.floating || choice.modelData === "bottom" || choice.modelData === "left"
          fillColor: choice.active ? Colors.primary : Colors.hintText
        }

        // The start, center and end widgets.
        Repeater {
          model: [0.14, 0.5, 0.86]
          Rectangle {
            required property real modelData
            readonly property int length: modelData === 0.5 ? 18 : 10
            width: choice.vertical ? 3 : length
            height: choice.vertical ? length : 3
            x: Math.round((choice.vertical ? bar.width / 2 : bar.width * modelData) - width / 2)
            y: Math.round((choice.vertical ? bar.height * modelData : bar.height / 2) - height / 2)
            color: Colors.barSurface
          }
        }
      }

      NText {
        id: label
        anchors.top: monitor.bottom
        anchors.topMargin: Tokens.spaceMd
        anchors.horizontalCenter: monitor.horizontalCenter
        text: choice.modelData.charAt(0).toUpperCase() + choice.modelData.slice(1)
        color: choice.active ? Colors.primary : Colors.surfaceTextMuted
      }

      HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
      }
      TapHandler {
        onTapped: root.selected(choice.modelData)
      }
    }
  }
}
