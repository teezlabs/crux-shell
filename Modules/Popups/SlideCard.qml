import QtQuick
import qs.Commons
import qs.Widgets

// Pins a popup flush to the bar's edge and collapses it into the bar on close (docs/design-notes.md, "Slide-to-close").
Item {
  id: root

  required property var host // PopupHost's own PanelWindow — gives host.width/height to position against (not an Item, so untyped)
  property string barPos: "top" // "top" | "bottom" | "left" | "right"
  // Named shown, not open, so open()/close()/toggle() can be functions, as in every Popups surface.
  property bool shown: false
  // Card name; PopupIpc derives "<name>" and "<name>_<screen>" from it.
  property string popupName: ""
  // Inset applied to the content layer on all four sides.
  property real contentMargins: Tokens.spaceXl
  property real cardWidth: 300
  property real cardHeight: 200
  // Position along the bar; lines up with the triggering icon when set, centred otherwise.
  property real crossPos: (root.barLeft || root.barRight) ? (root.host.height - root.cardHeight) / 2 : (root.host.width - root.cardWidth) / 2

  readonly property bool barLeft: root.barPos === "left"
  readonly property bool barRight: root.barPos === "right"
  readonly property bool barBottom: root.barPos === "bottom"
  readonly property bool barTop: !root.barLeft && !root.barRight && !root.barBottom

  // On a strip the card covers the bar's line so the outlines join; otherwise it stands off by the bar's margin.
  readonly property real barOffset: Tokens.barExtent + (Tokens.barStrip ? (Settings.data.bar.showBorder ? -Tokens.barBorderGrowPx - 1 : 0) : Tokens.barMargin)
  // A joined card's border grows outward like the bar's, on every side but the bar's.
  readonly property real _grow: Tokens.barStrip ? Tokens.barBorderGrow : 0
  readonly property real _growLeft: root.barLeft ? 0 : root._grow
  readonly property real _growTop: root.barTop ? 0 : root._grow
  readonly property real _growX: root._grow * ((root.barLeft || root.barRight) ? 1 : 2)
  readonly property real _growY: root._grow * ((root.barTop || root.barBottom) ? 1 : 2)
  // Keeps the card within a floating bar's ends.
  readonly property real crossInset: Math.max(8, Tokens.barMargin)

  default property alias content: contentLayer.data

  function toggle() {
    root.shown = !root.shown;
  }

  function open() {
    root.shown = true;
  }

  function close() {
    root.shown = false;
  }

  // Opens aligned to (x, y), clamped on screen; a second call closes.
  function openAt(x, y) {
    if (root.shown) {
      root.shown = false;
      return;
    }
    // Bar widgets map into the bar window, which a floating bar insets by its margin.
    const anchor = ((root.barLeft || root.barRight) ? y : x) + Tokens.barWindowMargin;
    // A binding, so content that fills in after opening re-clamps the card.
    root.crossPos = Qt.binding(() => root._clampCross(anchor));
    root.shown = true;
  }

  // Morph mode: also collapses along the bar to the triggering module's size. -1 disables.
  property real morphExtent: -1
  property real morphCross: 0
  // Morph even on a docked strip; otherwise only a detached bar morphs.
  property bool alwaysMorph: false
  property bool _snap: false
  readonly property bool morphing: root.morphExtent >= 0 && (root.alwaysMorph || Tokens.barFloating)

  // Pushed as soon as the module is laid out, so the closed card already rests folded into it.
  function setMorphSource(x, y, w, h) {
    const vertical = root.barLeft || root.barRight;
    root.morphExtent = vertical ? h : w;
    root.morphCross = (vertical ? y : x) + Tokens.barWindowMargin;
    if (!root.shown && root.morphing)
      root.crossPos = root.morphCross;
  }

  // The pill cuts top-right and bottom-left; where that cut lands on the joining side, stop short of it.
  readonly property real _startCut: Tokens.barPill && (root.barTop || root.barLeft) ? Tokens.chamferBarFloating : 0
  readonly property real _endCut: Tokens.barPill && (root.barBottom || root.barRight) ? Tokens.chamferBarFloating : 0

  function _clampCross(v) {
    const lo = root.crossInset + root._startCut;
    const hi = (root.barLeft || root.barRight) ? root.host.height - root.cardHeight - root.crossInset - root._endCut : root.host.width - root.cardWidth - root.crossInset - root._endCut;
    return Math.max(lo, Math.min(v, hi));
  }

  // Centred on the module it unfolds from.
  function _openCross() {
    const size = (root.barLeft || root.barRight) ? root.cardHeight : root.cardWidth;
    return root._clampCross(root.morphCross + root.morphExtent / 2 - size / 2);
  }

  // Opens out of the module at (x, y, w, h): morphs when detached, otherwise like openAt. Toggles.
  function openFrom(x, y, w, h) {
    if (root.shown) {
      root.shown = false;
      return;
    }
    // Fold onto the module instantly first; a card never tapped before rests at full width.
    root._snap = true;
    root.setMorphSource(x, y, w, h);
    if (root.morphing)
      root.crossPos = root.morphCross;
    root._snap = false;
    if (!root.morphing) {
      root.openAt(x, y);
      return;
    }
    root.shown = true;
  }

  // True from closing until folded flat. Outside that a closed card isn't painted: moving the bar to another edge
  // swaps its flat side, and the size animations would flash it at full size on the way.
  property bool _folding: false
  readonly property real _travel: (root.barLeft || root.barRight) ? root.width : root.height
  on_TravelChanged: if (root._travel <= 0)
    root._folding = false

  // Follows shown once the duration is set, so closing is quicker than opening.
  property bool _open: false
  property int _duration: Tokens.durationSlide

  onShownChanged: {
    root._folding = !root.shown;
    root._duration = root.shown ? Tokens.durationSlide : Tokens.durationQuick;
    root._open = root.shown;
    if (root.morphing)
      root.crossPos = root.shown ? Qt.binding(() => root._openCross()) : root.morphCross;
  }

  // Travel axis collapses to 0; the cross axis keeps full size unless morphing.
  readonly property real _crossClosed: root.morphing ? root.morphExtent : -1
  readonly property real _animWidth: (root.barLeft || root.barRight) ? (root._open ? root.cardWidth : 0) : (root._open || !root.morphing ? root.cardWidth : root._crossClosed)
  readonly property real _animHeight: (root.barTop || root.barBottom) ? (root._open ? root.cardHeight : 0) : (root._open || !root.morphing ? root.cardHeight : root._crossClosed)

  width: _animWidth
  height: _animHeight
  // The clip that hides the collapsing content lives on `body`.
  clip: false

  Behavior on width {
    enabled: !root._snap
    NumberAnimation {
      duration: root._duration
      easing.type: Tokens.easingSlide
    }
  }
  Behavior on height {
    enabled: !root._snap
    NumberAnimation {
      duration: root._duration
      easing.type: Tokens.easingSlide
    }
  }
  Behavior on crossPos {
    enabled: root.morphing && !root._snap
    NumberAnimation {
      duration: root._duration
      easing.type: Tokens.easingSlide
    }
  }

  // The bar-facing edge stays pinned, so the card grows out of the bar.
  x: root.barLeft ? root.barOffset : (root.barRight ? root.host.width - root.barOffset - root.width : root.crossPos)
  y: root.barBottom ? root.host.height - root.barOffset - root.height : (root.barLeft || root.barRight ? root.crossPos : root.barOffset)

  // Cast outside `body`, which clips; cut off on the bar's side so it never crosses the join.
  Item {
    id: shadowClip
    readonly property real pad: Tokens.shadowBlurPanel + Tokens.shadowOffsetPanel
    anchors.fill: body
    anchors.leftMargin: root.barLeft ? 0 : -pad
    anchors.topMargin: root.barTop ? 0 : -pad
    anchors.rightMargin: root.barRight ? 0 : -pad
    anchors.bottomMargin: root.barBottom ? 0 : -pad
    clip: true
    visible: (root.shown || root._folding) && root._travel > 0

    Chamfer {
      x: root.barLeft ? 0 : shadowClip.pad
      y: root.barTop ? 0 : shadowClip.pad
      width: root.width + root._growX
      height: root.height + root._growY
      chamferSize: Tokens.chamferPanel
      chamferExtra: Tokens.barStrip ? Tokens.barBorderChamferExtra : 0
      cutTopLeft: root.barBottom || root.barRight
      cutTopRight: root.barBottom || root.barLeft
      cutBottomLeft: root.barTop || root.barRight
      cutBottomRight: root.barTop || root.barLeft
      // A sliver blows the effect's padding up past the maximum texture size.
      shadow: shadowClip.visible && width > Tokens.chamferPanel * 2 && height > Tokens.chamferPanel * 2
    }
  }

  Item {
    id: body
    anchors.fill: parent
    anchors.leftMargin: -root._growLeft
    anchors.topMargin: -root._growTop
    anchors.rightMargin: root.barRight ? 0 : -root._grow
    anchors.bottomMargin: root.barBottom ? 0 : -root._grow
    clip: true
    // Not visible: that would hide the content from its own layout and lose the card's height.
    opacity: root.shown || root._folding ? 1 : 0

  Chamfer {
    // Morph mode draws the outline at the animating size; otherwise full size, clipped.
    width: (root.morphing ? root.width : root.cardWidth) + root._growX
    height: (root.morphing ? root.height : root.cardHeight) + root._growY
    // Drawn at full size from the fixed corner and clipped, so the chamfer never stretches.
    x: root.barRight ? root.width - root.cardWidth : 0
    y: root.barBottom ? root.height - root.cardHeight : 0
    chamferSize: Tokens.chamferPanel
    chamferExtra: Tokens.barStrip ? Tokens.barBorderChamferExtra : 0
    fillCutExtra: root._grow / 2
    // Cut only the far corners and skip the bar-side stroke, so the card grows out of the bar.
    cutTopLeft: root.barBottom || root.barRight
    cutTopRight: root.barBottom || root.barLeft
    cutBottomLeft: root.barTop || root.barRight
    cutBottomRight: root.barTop || root.barLeft
    omitStrokeSide: !Tokens.barStrip ? "" : (root.barBottom ? "bottom" : (root.barLeft ? "left" : (root.barRight ? "right" : "top")))
    fillColor: Colors.alpha(Colors.surface, Tokens.barStrip ? Settings.data.bar.barBackgroundOpacity : Tokens.panelOpacity)
    // Joined popups carry on the bar's own line, when the Border option is on.
    strokeColor: !Tokens.barStrip ? Colors.outline : Settings.data.bar.showBorder ? Colors.barLine : "transparent"
    strokeWidth: Tokens.barStrip ? Settings.data.bar.borderWidth : Tokens.borderPanel
    // The shadow is shadowClip's: body clips for the collapse, which would cut it off.
    rimLight: (root.barLeft || root.barRight) && !Tokens.barStrip
  }

  // Keeps clicks on the card from reaching the host's click-outside handler.
  MouseArea {
    width: root.cardWidth + root._growX
    height: root.cardHeight + root._growY
    x: root.barRight ? root.width - root.cardWidth : 0
    y: root.barBottom ? root.height - root.cardHeight : 0
    onClicked: {}
  }

  Item {
    id: contentLayer
    width: root.cardWidth - root.contentMargins * 2
    height: root.cardHeight - root.contentMargins * 2
    x: (root.barRight ? root.width - root.cardWidth : 0) + root._growLeft + root.contentMargins
    y: (root.barBottom ? root.height - root.cardHeight : 0) + root._growTop + root.contentMargins
    // The content can't morph with the frame, so it fades in behind it.
    opacity: root.morphing && !root._open ? 0 : 1
    Behavior on opacity {
      NumberAnimation {
        duration: root._duration
        easing.type: Tokens.easingSlide
      }
    }
  }

  }
}
