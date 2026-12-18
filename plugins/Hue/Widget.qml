import QtQuick
import Quickshell
import qs.Commons
import qs.Modules.Popups
import qs.Modules.Bar.Extras
import "."

// Hue bulb icon; control lives in the hue popup, pairing in Settings > Plugins > Philips Hue.
Item {
  id: root

  property var screen: null
  property string section: ""
  property int sectionWidgetIndex: -1
  property bool invertChamfer: false

  readonly property var group: HueBridge.selectedGroup
  readonly property bool lit: HueBridge.paired && group && group.on

  implicitWidth: btn.implicitWidth
  implicitHeight: btn.implicitHeight
  width: implicitWidth
  height: implicitHeight

  BarIconButton {
    id: btn
    invertChamfer: root.invertChamfer
    onTapped: {
      var pos = root.mapToItem(null, 0, 0);
      Popups.openFrom("hue", root.screen, pos.x, pos.y, root.width, root.height);
    }
    onSecondaryTapped: {
      if (HueBridge.paired && root.group)
        root.group.setOn(!root.group.on);
    }

    // Bulb glyph: round head and screw-base lines.
    Canvas {
      anchors.centerIn: parent
      width: 12
      height: 14
      readonly property color drawColor: !HueBridge.paired ? Colors.disabledText : (root.lit ? Colors.primary : Colors.surfaceTextMuted)
      onDrawColorChanged: requestPaint()
      onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        ctx.strokeStyle = drawColor;
        ctx.fillStyle = drawColor;
        ctx.lineWidth = 1.2;

        // Bulb head
        ctx.beginPath();
        ctx.arc(width / 2, 5, 4.5, 0, Math.PI * 2);
        if (root.lit)
          ctx.fill();
        else
          ctx.stroke();

        // Screw base (two rungs + bottom cap)
        ctx.beginPath();
        ctx.moveTo(width / 2 - 2, 9);
        ctx.lineTo(width / 2 + 2, 9);
        ctx.moveTo(width / 2 - 2, 11);
        ctx.lineTo(width / 2 + 2, 11);
        ctx.stroke();
        ctx.fillRect(width / 2 - 1.5, 12, 3, 1.5);
      }
    }
  }
}
