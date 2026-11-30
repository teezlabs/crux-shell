import QtQuick
import qs.Commons

// Glides a Flickable a fixed step per mouse-wheel notch, and moves it 1:1 with touchpad pixel deltas.
WheelHandler {
  id: root

  required property Flickable flickable
  property real step: Tokens.scrollWheelStep

  function stop(): void {
    glide.stop();
  }

  function _clamp(y) {
    const top = root.flickable.originY;
    return Math.max(top, Math.min(top + root.flickable.contentHeight - root.flickable.height, y));
  }

  target: null
  acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
  onWheel: event => {
    if (root.flickable.contentHeight <= root.flickable.height || (event.angleDelta.y === 0 && event.pixelDelta.y === 0)) {
      event.accepted = false;
      return;
    }
    // Touchpads scroll in phases; a declined one never reaches the Flickable (docs/qml-gotchas.md).
    if (event.phase !== Qt.NoScrollPhase) {
      glide.stop();
      const dy = event.pixelDelta.y !== 0 ? event.pixelDelta.y : event.angleDelta.y / 8;
      root.flickable.contentY = root._clamp(root.flickable.contentY - dy);
      return;
    }
    if (event.angleDelta.y === 0) {
      event.accepted = false;
      return;
    }
    const from = glide.running ? glide.to : root.flickable.contentY;
    glide.to = root._clamp(from - event.angleDelta.y / 120 * root.step);
    glide.restart();
  }

  property NumberAnimation _glide: NumberAnimation {
    id: glide
    target: root.flickable
    property: "contentY"
    duration: Tokens.durationScrollGlide
    easing.type: Tokens.easingScrollGlide
  }
}
