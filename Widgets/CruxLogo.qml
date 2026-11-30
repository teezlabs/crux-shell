import QtQuick
import QtQuick.Shapes
import qs.Commons

// Crux mark from Assets/Logo/crux.svg (48×48 viewBox), drawn as a path so it takes the accent directly.
Item {
  id: root

  property color tintColor: Colors.primary

  Shape {
    anchors.centerIn: parent
    width: 48
    height: 48
    scale: Math.min(root.width, root.height) / 48
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      fillColor: root.tintColor
      strokeWidth: -1
      PathSvg {
        path: "M44 16L32 4L16 4L4 16L4 32L16 44L32 44L44 32L37 27.9L27.9 37L20.1 37L11 27.9L11 20.1L20.1 11L27.9 11L37 20.1ZM31.5 19L36.5 24L31.5 29L26.5 24Z"
      }
    }
  }
}
