import QtQuick
import qs.Commons

// Material slider: a thick track split around a bar handle; continuous, since settings ranges don't suit SegMeter cells.
Item {
  id: root

  property real from: 0
  property real to: 1
  property real value: 0
  property real stepSize: 0
  signal moved(real value)

  implicitWidth: 200
  implicitHeight: 20
  opacity: enabled ? 1 : 0.5

  // Where a drag left the handle. `value` is never assigned, so the caller's binding survives.
  property real _drag: NaN
  onValueChanged: root._drag = NaN
  readonly property real _shown: isNaN(root._drag) ? root.value : root._drag
  readonly property real _ratio: root.to > root.from ? Math.max(0, Math.min(1, (root._shown - root.from) / (root.to - root.from))) : 0

  function _setFromX(x) {
    var ratio = Math.max(0, Math.min(1, x / root.width));
    var raw = root.from + ratio * (root.to - root.from);
    if (root.stepSize > 0)
      raw = Math.round(raw / root.stepSize) * root.stepSize;
    raw = Math.max(root.from, Math.min(root.to, raw));
    root._drag = raw;
    root.moved(raw);
  }

  Chamfer {
    anchors.verticalCenter: parent.verticalCenter
    width: Math.max(0, thumb.x - 4)
    height: 8
    visible: width > 2
    chamferSize: Tokens.chamferModule / 2
    cutBottomLeft: true
    fillColor: Colors.primary
  }
  Chamfer {
    anchors.verticalCenter: parent.verticalCenter
    x: thumb.x + thumb.width + 4
    width: Math.max(0, root.width - x)
    height: 8
    visible: width > 2
    chamferSize: Tokens.chamferModule / 2
    cutTopRight: true
    fillColor: Colors.flatHover
  }

  Rectangle {
    id: thumb
    width: 4
    height: parent.height
    x: root._ratio * (root.width - width)
    color: Colors.primary
  }

  MouseArea {
    anchors.fill: parent
    anchors.margins: -4
    cursorShape: Qt.PointingHandCursor
    // Keeps an ancestor Flickable from stealing a slightly diagonal drag.
    preventStealing: true
    onPressed: mouse => root._setFromX(mouse.x - 4)
    onPositionChanged: mouse => {
      if (pressed)
        root._setFromX(mouse.x - 4);
    }
  }
}
