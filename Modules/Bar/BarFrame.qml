import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs.Commons

// The non-floating bar's frame: a thin border on the other three edges, with cut corners around the desktop.
Scope {
  id: root

  property var targetScreen: null
  property string barPosition: "top"
  // Whether this screen's bar is framed, and whether to draw it: off while the bar moves, the space stays.
  property bool reserved: false
  property bool shown: false

  readonly property int thickness: Tokens.frameThickness

  // Reserves all four edges, the bar's included, since the bar would otherwise be pushed in by the two beside it.
  // Separate from the painting so a bar move only changes a zone, never an anchor.
  component Edge: PanelWindow {
    id: edge
    required property string side

    screen: root.targetScreen
    visible: root.reserved
    color: "transparent"
    anchors {
      top: edge.side !== "bottom"
      bottom: edge.side !== "top"
      left: edge.side !== "right"
      right: edge.side !== "left"
    }
    implicitWidth: root.thickness
    implicitHeight: root.thickness
    exclusiveZone: root.barPosition === edge.side ? Tokens.barExtent : root.thickness
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "crux-frame-space"
  }

  Edge {
    side: "top"
  }
  Edge {
    side: "bottom"
  }
  Edge {
    side: "left"
  }
  Edge {
    side: "right"
  }

  PanelWindow {
    id: paint

    screen: root.targetScreen
    visible: root.shown
    color: "transparent"
    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Top
    // The bar's namespace, so the user's blur rule treats the frame and the bar alike.
    WlrLayershell.namespace: "crux-bar"

    // Everything but the bar window's own strip, which the bar paints.
    readonly property real x0: root.barPosition === "left" ? Tokens.barExtent : 0
    readonly property real y0: root.barPosition === "top" ? Tokens.barExtent : 0
    readonly property real x1: width - (root.barPosition === "right" ? Tokens.barExtent : 0)
    readonly property real y1: height - (root.barPosition === "bottom" ? Tokens.barExtent : 0)

    // The edges of the hole.
    readonly property real hl: root.barPosition === "left" ? x0 : root.thickness
    readonly property real ht: root.barPosition === "top" ? y0 : root.thickness
    readonly property real hr: root.barPosition === "right" ? x1 : width - root.thickness
    readonly property real hb: root.barPosition === "bottom" ? y1 : height - root.thickness
    // The line sits just inside the hole: centred on its edge, the bar window covers half of it.
    readonly property real line: Settings.data.bar.showBorder ? Settings.data.bar.borderWidth : Tokens.borderPanel
    readonly property var outline: {
      const d = paint.line / 2;
      const c = Tokens.frameCut;
      const l = hl + d, t = ht + d, r = hr - d, b = hb - d;
      return [Qt.point(l + c, t), Qt.point(r - c, t), Qt.point(r, t + c), Qt.point(r, b - c), Qt.point(r - c, b), Qt.point(l + c, b), Qt.point(l, b - c), Qt.point(l, t + c), Qt.point(l + c, t)];
    }

    readonly property color fill: Colors.alpha(Colors.barSurface, Settings.data.bar.barBackgroundOpacity)

    // Four strips and four corner triangles, none overlapping. A single path with a hole filled the hole after a move.
    component Strip: Rectangle {
      color: paint.fill
    }
    Strip {
      x: paint.x0
      y: paint.y0
      width: paint.x1 - paint.x0
      height: paint.ht - paint.y0
    }
    Strip {
      x: paint.x0
      y: paint.hb
      width: paint.x1 - paint.x0
      height: paint.y1 - paint.hb
    }
    Strip {
      x: paint.x0
      y: paint.ht
      width: paint.hl - paint.x0
      height: paint.hb - paint.ht
    }
    Strip {
      x: paint.hr
      y: paint.ht
      width: paint.x1 - paint.hr
      height: paint.hb - paint.ht
    }

    Shape {
      anchors.fill: parent
      preferredRendererType: Shape.CurveRenderer

      ShapePath {
        fillColor: paint.fill
        strokeColor: "transparent"
        strokeWidth: 0

        PathPolyline {
          path: [Qt.point(paint.hl, paint.ht), Qt.point(paint.hl + Tokens.frameCut, paint.ht), Qt.point(paint.hl, paint.ht + Tokens.frameCut), Qt.point(paint.hl, paint.ht)]
        }
        PathPolyline {
          path: [Qt.point(paint.hr, paint.ht), Qt.point(paint.hr, paint.ht + Tokens.frameCut), Qt.point(paint.hr - Tokens.frameCut, paint.ht), Qt.point(paint.hr, paint.ht)]
        }
        PathPolyline {
          path: [Qt.point(paint.hr, paint.hb), Qt.point(paint.hr - Tokens.frameCut, paint.hb), Qt.point(paint.hr, paint.hb - Tokens.frameCut), Qt.point(paint.hr, paint.hb)]
        }
        PathPolyline {
          path: [Qt.point(paint.hl, paint.hb), Qt.point(paint.hl, paint.hb - Tokens.frameCut), Qt.point(paint.hl + Tokens.frameCut, paint.hb), Qt.point(paint.hl, paint.hb)]
        }
      }

      ShapePath {
        fillColor: "transparent"
        strokeColor: Colors.frameLine
        strokeWidth: paint.line

        PathPolyline {
          path: paint.outline
        }
      }
    }
  }
}
