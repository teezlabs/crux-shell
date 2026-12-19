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
  // Off while the bar isn't framed on this screen.
  property bool shown: false

  readonly property int thickness: Tokens.frameThickness

  // Reserves each edge. Separate from the painting so a bar move only changes a size, never an anchor.
  component Edge: PanelWindow {
    id: edge
    required property string side

    screen: root.targetScreen
    visible: root.shown
    color: "transparent"
    anchors {
      top: edge.side !== "bottom"
      bottom: edge.side !== "top"
      left: edge.side !== "right"
      right: edge.side !== "left"
    }
    implicitWidth: root.thickness
    implicitHeight: root.thickness
    exclusiveZone: root.barPosition === edge.side ? 0 : root.thickness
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

    // The hole, clockwise from the top left cut.
    readonly property real hl: root.barPosition === "left" ? x0 : root.thickness
    readonly property real ht: root.barPosition === "top" ? y0 : root.thickness
    readonly property real hr: root.barPosition === "right" ? x1 : width - root.thickness
    readonly property real hb: root.barPosition === "bottom" ? y1 : height - root.thickness
    readonly property var hole: {
      const c = Tokens.frameCut;
      return [Qt.point(hl + c, ht), Qt.point(hr - c, ht), Qt.point(hr, ht + c), Qt.point(hr, hb - c), Qt.point(hr - c, hb), Qt.point(hl + c, hb), Qt.point(hl, hb - c), Qt.point(hl, ht + c), Qt.point(hl + c, ht)];
    }

    Shape {
      anchors.fill: parent
      preferredRendererType: Shape.CurveRenderer

      ShapePath {
        fillColor: Colors.alpha(Colors.barSurface, Settings.data.bar.barBackgroundOpacity)
        fillRule: ShapePath.OddEvenFill
        strokeColor: "transparent"
        strokeWidth: 0

        PathPolyline {
          path: [Qt.point(paint.x0, paint.y0), Qt.point(paint.x1, paint.y0), Qt.point(paint.x1, paint.y1), Qt.point(paint.x0, paint.y1), Qt.point(paint.x0, paint.y0)]
        }
        PathPolyline {
          path: paint.hole
        }
      }

      ShapePath {
        fillColor: "transparent"
        strokeColor: Settings.data.bar.showBorder ? Colors.alpha(Colors.primary, 0.32) : Colors.outline
        strokeWidth: Settings.data.bar.showBorder ? Settings.data.bar.borderWidth : Tokens.borderPanel

        PathPolyline {
          path: paint.hole
        }
      }
    }
  }
}
