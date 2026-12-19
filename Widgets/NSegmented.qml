import QtQuick
import QtQuick.Layouts
import qs.Commons

// Material segmented buttons, chamfered: exactly one selected, bindable straight to a setting.
RowLayout {
  id: root

  // ["top", "bottom"] or [{key, label}] — a bare string is its own key.
  property var model: []
  property string currentKey: ""
  property real tileWidth: 70
  property real tileHeight: 28
  property bool uppercase: true

  signal selected(string key)

  readonly property var entries: {
    const out = [];
    for (const item of root.model || []) {
      if (item === null || item === undefined)
        continue;
      if (typeof item === "string")
        out.push({
          "key": item,
          "label": item
        });
      else
        out.push({
          "key": item.key !== undefined ? item.key : item.id,
          "label": item.label !== undefined ? item.label : (item.key !== undefined ? item.key : item.id)
        });
    }
    return out;
  }

  spacing: 6

  Repeater {
    model: root.entries

    delegate: Item {
      id: tile
      required property var modelData
      readonly property bool active: root.currentKey === tile.modelData.key

      Layout.preferredWidth: implicitWidth
      Layout.preferredHeight: root.tileHeight
      implicitWidth: Math.max(root.tileWidth, tileLabel.implicitWidth + 20)
      implicitHeight: root.tileHeight

      Chamfer {
        anchors.fill: parent
        chamferSize: Tokens.chamferIcon
        cutTopRight: true
        cutBottomLeft: true
        fillColor: tile.active ? Colors.primary : (tileHover.hovered ? Colors.flatHover : Colors.flatFill)
      }

      NText {
        id: tileLabel
        anchors.centerIn: parent
        text: root.uppercase ? String(tile.modelData.label).toUpperCase() : tile.modelData.label
        size: NText.Size.Caption
        tracking: true
        color: tile.active ? Colors.primaryText : Colors.surfaceTextMuted
      }

      HoverHandler {
        id: tileHover
        cursorShape: Qt.PointingHandCursor
      }
      TapHandler {
        onTapped: {
          root.currentKey = tile.modelData.key;
          root.selected(tile.modelData.key);
        }
      }
    }
  }
}
