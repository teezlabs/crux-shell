import QtQuick
import qs.Commons
import qs.Widgets

// Dotted ring gauge for Control Center telemetry, a deliberate exception to the no-radius rule.
Item {
  id: root

  property real percent: 0 // 0..100
  property color trackColor: Colors.dotOff
  property color fillColor: Colors.primary
  property string value: ""
  property string label: ""

  implicitWidth: 52
  implicitHeight: 52

  Canvas {
    id: canvas
    anchors.fill: parent
    readonly property real pct: root.percent
    readonly property color track: root.trackColor
    readonly property color fill: root.fillColor
    onPctChanged: requestPaint()
    onTrackChanged: requestPaint()
    onFillChanged: requestPaint()
    onPaint: {
      var ctx = getContext("2d");
      ctx.reset();
      var cx = width / 2;
      var cy = height / 2;
      var r = Math.min(width, height) / 2 - 4;
      var start = Math.PI * 0.75;
      var span = Math.PI * 1.5;
      var dots = 19;
      var frac = Math.max(0, Math.min(1, pct / 100));
      var lit = frac > 0 ? Math.max(1, Math.round(frac * dots)) : 0;

      for (var i = 0; i < dots; i++) {
        var a = start + span * i / (dots - 1);
        ctx.fillStyle = i < lit ? fill : track;
        ctx.beginPath();
        ctx.arc(cx + r * Math.cos(a), cy + r * Math.sin(a), 2, 0, Math.PI * 2);
        ctx.fill();
      }
    }
  }

  Column {
    anchors.centerIn: parent
    spacing: 0

    NText {
      anchors.horizontalCenter: parent.horizontalCenter
      text: root.value
      color: Colors.surfaceText
      size: NText.Size.Caption
      font.weight: Font.DemiBold
    }
    NText {
      tracking: true
      anchors.horizontalCenter: parent.horizontalCenter
      text: root.label
      color: Colors.labelText
      font.pixelSize: Tokens.labelXsSize - 1
      font.letterSpacing: Tokens.labelXsSize * Tokens.labelXsTracking
    }
  }
}
