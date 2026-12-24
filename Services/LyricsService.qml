pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.Services

// Time-synced lyrics for the active player, from LRCLIB; works only while a view holds a reference.
Singleton {
  id: root

  property int refCount: 0
  function acquire(): void {
    root.refCount = root.refCount + 1;
  }
  function release(): void {
    root.refCount = Math.max(0, root.refCount - 1);
  }

  readonly property var player: MediaService.activePlayer
  readonly property string artist: root.player ? (root.player.trackArtist || "") : ""
  readonly property string title: root.player ? (root.player.trackTitle || "") : ""
  readonly property string key: root.artist && root.title ? root.artist + "\n" + root.title : ""

  property var cache: ({})
  // [{time, text}] for the current track; empty when there are none.
  readonly property var lines: root.cache[root.key] || []

  // True once it is known there are none, so not while still loading.
  readonly property bool missing: root.title !== "" && (!root.artist || (root.cache[root.key] !== undefined && !root.lines.length))

  property int _tick: 0
  readonly property int index: {
    root._tick;
    if (!root.player || !root.lines.length)
      return -1;
    var now = root.player.position;
    var i = -1;
    while (i + 1 < root.lines.length && root.lines[i + 1].time <= now)
      i++;
    return i;
  }

  function parse(lrc: string): var {
    var out = [];
    for (const row of lrc.split("\n")) {
      const m = row.match(/^\[(\d+):(\d+(?:\.\d+)?)\](.*)$/);
      if (m)
        out.push({
          "time": Number(m[1]) * 60 + Number(m[2]),
          "text": m[3].trim()
        });
    }
    return out;
  }

  function store(key: string, lines: var): void {
    var next = Object.assign({}, root.cache);
    next[key] = lines;
    root.cache = next;
  }

  function fetch(): void {
    const key = root.key;
    if (!root.refCount || !key || root.cache[key] !== undefined)
      return;
    const length = MediaService.length;
    const xhr = new XMLHttpRequest();
    xhr.onreadystatechange = () => {
      if (xhr.readyState !== XMLHttpRequest.DONE || xhr.status !== 200)
        return;
      // Only a version about as long as this one stays in time.
      let best = null;
      let bestGap = 4;
      for (const hit of JSON.parse(xhr.responseText)) {
        const gap = length > 0 ? Math.abs(hit.duration - length) : 0;
        if (hit.syncedLyrics && gap < bestGap) {
          best = hit;
          bestGap = gap;
        }
      }
      root.store(key, best ? root.parse(best.syncedLyrics) : []);
    };
    xhr.open("GET", "https://lrclib.net/api/search?track_name=" + encodeURIComponent(root.title) + "&artist_name=" + encodeURIComponent(root.artist));
    xhr.send();
  }

  onKeyChanged: settle.restart()
  onRefCountChanged: settle.restart()

  // Players publish title, artist and length one at a time.
  Timer {
    id: settle
    interval: 400
    onTriggered: root.fetch()
  }

  // MPRIS has no position events during playback.
  Timer {
    interval: 200
    repeat: true
    running: root.refCount > 0 && root.lines.length > 0 && MediaService.isPlaying
    onTriggered: root._tick++
  }

  // Seeking while paused.
  Connections {
    target: root.player
    function onPositionChanged(): void {
      root._tick++;
    }
  }
}
