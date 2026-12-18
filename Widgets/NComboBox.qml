import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import qs.Commons

// Chamfered dropdown; model is [{key, label}] or plain strings. A Controls Popup escapes clipping ancestors.
Item {
  id: root

  property var model: []
  property string currentKey: ""
  property string placeholder: ""
  // Prefix before the value ("QUALITY: 1080p+") for compact filter rails.
  property string label: ""
  property int textSize: NText.Size.BodySm
  property real popupMaxHeight: 220
  // A long list (font families run to ~600) needs filtering to be usable.
  property bool searchable: false
  property bool flat: false
  property string query: ""

  signal selected(string key)

  readonly property bool opened: popup.opened

  function openPopup(): void {
    root.query = "";
    popup.open();
  }
  function closePopup(): void {
    popup.close();
  }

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

  readonly property var visibleEntries: {
    if (!root.searchable || root.query === "")
      return root.entries;
    const q = root.query.toLowerCase();
    return root.entries.filter(e => String(e.label).toLowerCase().indexOf(q) !== -1);
  }

  readonly property string currentLabel: {
    for (const e of root.entries) {
      if (e.key === root.currentKey)
        return e.label;
    }
    // A key missing from the model still reads better than the placeholder.
    return root.currentKey !== "" ? root.currentKey : root.placeholder;
  }

  implicitWidth: 180
  implicitHeight: 28
  opacity: enabled ? 1.0 : 0.5

  Chamfer {
    anchors.fill: parent
    chamferSize: Tokens.chamferIcon
    cutTopRight: true
    cutBottomLeft: true
    fillColor: root.flat ? (hover.hovered || popup.opened ? Colors.flatHover : Colors.flatFill) : (hover.hovered || popup.opened ? Colors.surfaceContainerHigh : Colors.surfaceContainer)
    strokeColor: popup.opened ? Colors.primary : Colors.outline
    strokeWidth: root.flat ? 0 : Tokens.borderModule
  }

  NText {
    id: valueLabel
    anchors.left: parent.left
    anchors.leftMargin: 10
    anchors.right: caret.left
    anchors.rightMargin: 6
    anchors.verticalCenter: parent.verticalCenter
    text: root.label === "" ? root.currentLabel : (root.label + ": " + root.currentLabel)
    size: root.textSize
    color: root.currentKey === "" ? (root.flat ? Colors.hintText : Colors.labelText) : Colors.surfaceText
  }

  // Caret drawn geometrically — no glyph font dependency.
  Canvas {
    id: caret
    anchors.right: parent.right
    anchors.rightMargin: 9
    anchors.verticalCenter: parent.verticalCenter
    width: 9
    height: 6
    readonly property color drawColor: Colors.surfaceTextMuted
    onDrawColorChanged: requestPaint()
    onPaint: {
      const ctx = getContext("2d");
      ctx.reset();
      ctx.strokeStyle = drawColor;
      ctx.lineWidth = 1.4;
      ctx.lineCap = "round";
      ctx.lineJoin = "round";
      ctx.beginPath();
      ctx.moveTo(0.5, 1);
      ctx.lineTo(width / 2, height - 1);
      ctx.lineTo(width - 0.5, 1);
      ctx.stroke();
    }
  }

  HoverHandler {
    id: hover
    enabled: root.enabled
    cursorShape: Qt.PointingHandCursor
  }

  TapHandler {
    enabled: root.enabled
    onTapped: popup.opened ? popup.close() : root.openPopup()
  }

  Popup {
    id: popup
    y: root.height + 2
    // Any margin of 0 or more keeps the popup inside the window.
    margins: Tokens.spaceMd
    width: root.width
    implicitHeight: Math.min(root.popupMaxHeight, list.contentHeight + 8 + (root.searchable ? 30 : 0))
    padding: 4

    background: Chamfer {
      chamferSize: Tokens.chamferIcon
      cutTopRight: true
      cutBottomLeft: true
      fillColor: Colors.surfaceContainerHigh
      strokeColor: Colors.outline
      strokeWidth: Tokens.borderModule
    }

    NTextInput {
      id: search
      visible: root.searchable
      height: visible ? 26 : 0
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right
      placeholderText: "Filter…"
      fillColor: Colors.surfaceContainer
      onTextEdited: text => root.query = text
    }

    ListView {
      id: list
      readonly property bool scrollable: contentHeight > height
      NSmoothWheel {
        flickable: list
      }
      // The fade and scrollbar say there's more: rows can end flush with the bottom edge.
      NScrollFade {
        id: fade
        flickable: list
      }
      layer.enabled: fade.active
      layer.effect: MultiEffect {
        maskEnabled: true
        maskSource: fade
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
      }
      ScrollBar.vertical: NScrollBar {
        scrollable: list.scrollable
      }
      anchors.top: root.searchable ? search.bottom : parent.top
      anchors.topMargin: root.searchable ? 4 : 0
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.bottom: parent.bottom
      clip: true
      model: root.visibleEntries
      currentIndex: -1
      boundsBehavior: Flickable.StopAtBounds

      delegate: Item {
        id: row
        required property var modelData
        width: list.width - (list.scrollable ? 4 + Tokens.spaceSm : 0)
        height: 24

        readonly property bool current: row.modelData.key === root.currentKey

        Rectangle {
          anchors.fill: parent
          color: row.current && root.flat ? Colors.flatActive : (rowHover.hovered ? Colors.surfaceContainer : "transparent")
        }

        // Selection marker, per the spec's left-edge marker convention.
        Rectangle {
          width: Tokens.borderMarker
          height: parent.height
          color: Colors.primary
          visible: row.current
        }

        NText {
          anchors.left: parent.left
          anchors.leftMargin: 10
          anchors.right: parent.right
          anchors.rightMargin: 8
          anchors.verticalCenter: parent.verticalCenter
          text: row.modelData.label
          size: root.textSize
          color: row.current ? Colors.primary : Colors.surfaceText
        }

        HoverHandler {
          id: rowHover
          cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
          onTapped: {
            root.currentKey = row.modelData.key;
            root.selected(row.modelData.key);
            popup.close();
          }
        }
      }
    }
  }
}
