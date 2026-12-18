import QtQuick
import qs.Commons
import qs.Widgets

// Tiles you drag into order, after noctalia's section editor; grids sharing a Group take each other's tiles.
Item {
  id: root

  component Group: QtObject {
    property var grids: []
    property Item source: null
    property int from: -1
    property Item target: null
    property int to: -1
  }

  // [{label, symbol, options, on, fixed}]; options shows the cog, on and fixed only count with `toggles`.
  property var items: []
  property int columns: 3
  // [{key, label}] for the trailing add tile; empty leaves it out.
  property var addModel: []
  property string addText: "Add"
  property bool removable: true
  property bool toggles: false
  // Tile whose options are open below the grid.
  property int openIndex: -1
  property Group group: Group {}

  signal added(string key)
  signal removed(int index)
  // `to` is where the tile ends up in `target`.
  signal moved(int from, Item target, int to)
  signal toggled(int index, bool on)
  signal optionsRequested(int index)

  readonly property int count: root.items.length
  readonly property bool dragging: root.group.source === root
  readonly property int gap: Tokens.spaceSm + Tokens.spaceXs
  readonly property int cellHeight: Tokens.rowHeight + Tokens.spaceSm
  readonly property real cellWidth: (root.width - root.gap * (root.columns - 1)) / root.columns
  readonly property int rows: Math.ceil((root.count + (root.addModel.length > 0 ? 1 : 0)) / root.columns)
  readonly property bool foreignOver: root.group.target === root && root.group.source !== root

  implicitHeight: Math.max(0, root.rows * (root.cellHeight + root.gap) - root.gap)

  Component.onCompleted: root.group.grids = root.group.grids.concat([root])
  Component.onDestruction: root.group.grids = root.group.grids.filter(g => g !== root)

  function slotX(slot: int): real {
    return (slot % root.columns) * (root.cellWidth + root.gap);
  }
  function slotY(slot: int): real {
    return Math.floor(slot / root.columns) * (root.cellHeight + root.gap);
  }

  // Where tile i sits while a drag is previewed.
  function slotOf(i: int): int {
    const g = root.group;
    if (!g.target)
      return i;
    let slot = i;
    if (g.source === root && i > g.from)
      slot--;
    if (g.target === root && slot >= g.to)
      slot++;
    return slot;
  }

  function slotAt(p: point): int {
    const col = Math.max(0, Math.min(root.columns - 1, Math.floor(p.x / (root.cellWidth + root.gap))));
    const row = Math.max(0, Math.floor(p.y / (root.cellHeight + root.gap)));
    return Math.min(row * root.columns + col, root.count - (root.dragging ? 1 : 0));
  }

  function trackDrag(p: point): void {
    for (const grid of root.group.grids) {
      const q = grid.mapFromItem(root, p.x, p.y);
      if (grid.visible && q.x >= 0 && q.x <= grid.width && q.y >= -grid.gap && q.y <= grid.height + grid.gap) {
        root.group.to = grid.slotAt(q);
        root.group.target = grid;
        return;
      }
    }
    root.group.target = null;
  }

  function endDrag(commit: bool): void {
    const g = root.group;
    const from = g.from;
    const target = g.target;
    const to = g.to;
    g.source = null;
    g.target = null;
    g.from = -1;
    g.to = -1;
    if (commit && target && !(target === root && from === to))
      root.moved(from, target, to);
  }

  Repeater {
    model: root.items

    delegate: Item {
      id: tile
      required property var modelData
      required property int index
      readonly property bool held: root.dragging && root.group.from === tile.index
      readonly property int slot: root.slotOf(tile.index)
      readonly property bool off: root.toggles && !tile.modelData.on
      property point heldAt

      width: root.cellWidth
      height: root.cellHeight
      x: tile.held ? tile.heldAt.x : root.slotX(tile.slot)
      y: tile.held ? tile.heldAt.y : root.slotY(tile.slot)
      z: tile.held ? 1 : 0

      // Only mid-drag, so opening the page or resizing doesn't send tiles sliding.
      Behavior on x {
        enabled: root.group.source !== null && !tile.held
        NumberAnimation {
          duration: Tokens.durationPanel
          easing.type: Tokens.easingPanel
        }
      }
      Behavior on y {
        enabled: root.group.source !== null && !tile.held
        NumberAnimation {
          duration: Tokens.durationPanel
          easing.type: Tokens.easingPanel
        }
      }

      Chamfer {
        anchors.fill: parent
        chamferSize: Tokens.chamferIcon
        cutTopRight: true
        cutBottomLeft: true
        fillColor: tile.held ? Colors.surfaceContainerHigh : (tileHover.hovered ? Colors.flatHover : Colors.flatFill)
        strokeColor: Colors.primary
        strokeWidth: tile.held ? Tokens.borderModule : 0
      }

      HoverHandler {
        id: tileHover
      }

      // A MouseArea, since preventStealing is what keeps the page's Flickable off the drag.
      MouseArea {
        anchors.fill: parent
        preventStealing: true
        cursorShape: tile.held ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        property point grip

        onPressed: mouse => grip = Qt.point(mouse.x, mouse.y)
        onPositionChanged: mouse => {
          const p = mapToItem(root, mouse.x, mouse.y);
          if (!tile.held) {
            if (Math.abs(mouse.x - grip.x) + Math.abs(mouse.y - grip.y) < drag.threshold)
              return;
            tile.heldAt = Qt.point(tile.x, tile.y);
            root.group.from = tile.index;
            root.group.source = root;
          }
          tile.heldAt = Qt.point(p.x - grip.x, p.y - grip.y);
          root.trackDrag(p);
        }
        // Deferred: the move rebuilds the Repeater and destroys this tile.
        onReleased: if (tile.held)
          Qt.callLater(root.endDrag, true)
        onCanceled: if (tile.held)
          root.endDrag(false)
      }

      // Grip dots.
      Grid {
        id: dots
        anchors.left: parent.left
        anchors.leftMargin: Tokens.spaceMd + Tokens.spaceXs
        anchors.verticalCenter: parent.verticalCenter
        columns: 2
        spacing: 3
        Repeater {
          model: 6
          Rectangle {
            width: 2
            height: 2
            color: tileHover.hovered ? Colors.surfaceTextMuted : Colors.disabledText
          }
        }
      }

      NSymbol {
        id: symbol
        anchors.left: dots.right
        anchors.leftMargin: Tokens.spaceMd + Tokens.spaceXs
        anchors.verticalCenter: parent.verticalCenter
        visible: name !== ""
        width: visible ? size : 0
        name: tile.modelData.symbol || ""
        size: 16
        color: tile.off ? Colors.disabledText : Colors.surfaceTextMuted
      }

      NText {
        anchors.left: symbol.visible ? symbol.right : dots.right
        anchors.leftMargin: Tokens.spaceMd + Tokens.spaceXs
        anchors.right: actions.left
        anchors.rightMargin: Tokens.spaceSm
        anchors.verticalCenter: parent.verticalCenter
        text: tile.modelData.label
        size: NText.Size.BodySm
        color: root.openIndex === tile.index ? Colors.primary : (tile.off ? Colors.labelText : Colors.surfaceText)
      }

      Row {
        id: actions
        anchors.right: parent.right
        anchors.rightMargin: Tokens.spaceMd
        anchors.verticalCenter: parent.verticalCenter
        spacing: Tokens.spaceSm

        TileButton {
          visible: !!tile.modelData.options
          name: "settings"
          color: hovered || root.openIndex === tile.index ? Colors.primary : Colors.labelText
          onClicked: root.optionsRequested(tile.index)
        }
        TileButton {
          visible: root.removable && tileHover.hovered && root.group.source === null
          name: "close"
          color: hovered ? Colors.error : Colors.labelText
          onClicked: Qt.callLater(root.removed, tile.index)
        }
        FlatToggle {
          visible: root.toggles && !tile.modelData.fixed
          checked: !!tile.modelData.on
          onToggled: checked => Qt.callLater(root.toggled, tile.index, checked)
        }
      }
    }
  }

  component TileButton: NSymbol {
    readonly property bool hovered: buttonArea.containsMouse
    signal clicked
    size: 16
    MouseArea {
      id: buttonArea
      anchors.fill: parent
      anchors.margins: -Tokens.spaceXs
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      onClicked: parent.clicked()
    }
  }

  FlatComboBox {
    id: adder
    visible: root.addModel.length > 0 && !root.foreignOver
    x: root.slotX(root.count)
    y: root.slotY(root.count)
    width: root.cellWidth
    height: root.cellHeight
    searchable: root.addModel.length > 10
    popupMaxHeight: 260
    model: root.addModel
    placeholder: "+ " + root.addText
    onSelected: key => {
      adder.currentKey = "";
      Qt.callLater(root.added, key);
    }
  }
}
