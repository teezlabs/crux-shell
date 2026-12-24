import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Services
import qs.Widgets

// The previous, current and next lyric line, or a note that the track has no synced lyrics.
ColumnLayout {
  id: root

  // True while on screen; lyrics are only fetched and followed then.
  property bool active: false

  visible: LyricsService.lines.length > 0 || LyricsService.missing
  spacing: Tokens.spaceXs

  property bool held: false
  function hold(want: bool): void {
    if (want === root.held)
      return;
    root.held = want;
    if (want)
      LyricsService.acquire();
    else
      LyricsService.release();
  }
  onActiveChanged: root.hold(root.active)
  Component.onCompleted: root.hold(root.active)
  Component.onDestruction: root.hold(false)

  NText {
    Layout.fillWidth: true
    visible: LyricsService.missing
    text: "No synced lyrics for this track"
    horizontalAlignment: Text.AlignHCenter
    color: Colors.labelText
    size: NText.Size.BodySm
  }

  Repeater {
    model: [-1, 0, 1]

    delegate: NText {
      required property int modelData
      readonly property bool current: modelData === 0
      visible: !LyricsService.missing
      readonly property var line: LyricsService.lines[LyricsService.index + modelData]

      Layout.fillWidth: true
      // A blank row keeps the popup from changing height between lines.
      text: line ? (line.text || "♪") : " "
      horizontalAlignment: Text.AlignHCenter
      color: current ? Colors.primary : Colors.labelText
      size: current ? NText.Size.BodyLg : NText.Size.BodySm
      elide: Text.ElideRight
      maximumLineCount: current ? 2 : 1
      wrapMode: current ? Text.WordWrap : Text.NoWrap
    }
  }
}
