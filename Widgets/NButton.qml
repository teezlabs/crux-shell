import QtQuick
import qs.Commons

// Material button, chamfered: tonal (default), filled for a call to action, tinted for destructive.
// TapHandler/HoverHandler only; a MouseArea breaks bar drag reordering.
Item {
  id: root

  property string text: ""
  // "neutral" | "accent" | "destructive"
  property string variant: "neutral"
  property bool uppercase: false
  property int textSize: NText.Size.Body
  property bool invertChamfer: false
  property real horizontalPadding: 12
  // Extra content left of the label — an icon, a swatch, a status dot.
  default property alias content: leading.data

  signal clicked
  signal rightClicked

  readonly property bool accent: root.variant === "accent"
  readonly property bool destructive: root.variant === "destructive"

  readonly property color fill: {
    if (root.accent)
      return hover.hovered ? Colors.mix(Colors.primary, Colors.surfaceText, 0.12) : Colors.primary;
    if (root.destructive)
      return Colors.alpha(Colors.error, hover.hovered ? 0.26 : 0.16);
    return hover.hovered ? Colors.flatHover : Colors.flatFill;
  }
  readonly property color labelColor: root.accent ? Colors.primaryText : root.destructive ? Colors.error : Colors.surfaceText

  implicitHeight: 30
  implicitWidth: leading.implicitWidth + (leading.implicitWidth > 0 && label.implicitWidth > 0 ? 6 : 0) + label.implicitWidth + root.horizontalPadding * 2
  opacity: enabled ? 1 : 0.4

  Chamfer {
    anchors.fill: parent
    chamferSize: Tokens.chamferIcon
    cutTopLeft: root.invertChamfer
    cutBottomRight: root.invertChamfer
    cutTopRight: !root.invertChamfer
    cutBottomLeft: !root.invertChamfer
    fillColor: root.fill
  }

  Row {
    anchors.centerIn: parent
    spacing: leading.implicitWidth > 0 && label.implicitWidth > 0 ? 6 : 0

    Item {
      id: leading
      anchors.verticalCenter: parent.verticalCenter
      implicitWidth: childrenRect.width
      implicitHeight: childrenRect.height
      width: implicitWidth
      height: implicitHeight
    }

    NText {
      id: label
      anchors.verticalCenter: parent.verticalCenter
      visible: root.text !== ""
      text: root.uppercase ? root.text.toUpperCase() : root.text
      size: root.textSize
      tracking: root.uppercase
      color: root.labelColor
    }
  }

  NPressFeedback {
    id: press
    scaleTarget: root
    chamferSize: Tokens.chamferIcon
    invertChamfer: root.invertChamfer
  }

  HoverHandler {
    id: hover
    enabled: root.enabled
    cursorShape: Qt.PointingHandCursor
  }
  TapHandler {
    enabled: root.enabled
    acceptedButtons: Qt.LeftButton
    onTapped: {
      press.trigger();
      root.clicked();
    }
  }
  TapHandler {
    enabled: root.enabled
    acceptedButtons: Qt.RightButton
    onTapped: root.rightClicked()
  }
}
