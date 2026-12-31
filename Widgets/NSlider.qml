import QtQuick
import qs.Commons

// Material slider: a thick track split around a bar handle; continuous, since settings ranges don't suit SegMeter cells.
Item {
  id: root

  property real from: 0
  property real to: 1
  property real value: 0
  property real stepSize: 0
  // Dots in place of the solid track.
  property bool dotted: false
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
    visible: !root.dotted && width > 2
    chamferSize: Tokens.chamferModule / 2
    cutBottomLeft: true
    fillColor: Colors.primary
  }
  Chamfer {
    anchors.verticalCenter: parent.verticalCenter
    x: thumb.x + thumb.width + 4
    width: Math.max(0, root.width - x)
    height: 8
    visible: !root.dotted && width > 2
    chamferSize: Tokens.chamferModule / 2
    cutTopRight: true
    fillColor: Colors.flatHover
  }

  Repeater {
    id: dots
    readonly property int pitch: 7
    model: root.dotted ? Math.floor((root.width + 3) / pitch) : 0

    delegate: Rectangle {
      required property int index
      anchors.verticalCenter: parent.verticalCenter
      // Spread over the whole width, so the last dot ends flush.
      x: Math.round(index * (root.width - width) / Math.max(1, dots.count - 1))
      width: 4
      height: 4
      radius: 2
      // The handle keeps a gap around itself.
      visible: x + width <= thumb.x - 2 || x >= thumb.x + thumb.width + 2
      color: x < thumb.x ? Colors.primary : Colors.dotOff
    }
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
