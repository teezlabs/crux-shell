import QtQuick
import qs.Commons
import qs.Services

// FFT bands from SpectrumService drawn like the weather curve: columns of dots, brightest on top. Holds cava only while `running`.
Item {
  id: root

  property bool running: false
  implicitHeight: 28

  onRunningChanged: running ? SpectrumService.acquire() : SpectrumService.release()
  Component.onCompleted: if (running)
    SpectrumService.acquire()
  Component.onDestruction: if (running)
    SpectrumService.release()

  Canvas {
    id: curve
    anchors.fill: parent

    // Canvas colours aren't bindings, so repaint on a theme change.
    readonly property color lineColor: Colors.primary
    readonly property int pitch: 5
    readonly property int dot: 3
    readonly property int columns: Math.floor((width + pitch - dot) / pitch)
    readonly property int rows: Math.floor((height + pitch - dot) / pitch)
    // The lit row of each column. A string, so frames that move no dot don't repaint.
    property string tops: ""

    function sample() {
      const raw = SpectrumService.values;
      const out = [];
      for (let c = 0; c < columns; c++) {
        const at = c / Math.max(1, columns - 1) * (raw.length - 1);
        const i = Math.max(0, Math.min(raw.length - 2, Math.floor(at)));
        const level = raw.length < 2 ? 0 : raw[i] + (raw[i + 1] - raw[i]) * (at - i);
        out.push(Math.round(Math.max(0, Math.min(1, level)) * (rows - 1)));
      }
      curve.tops = out.join(" ");
    }

    // Half of cava's rate: every repaint redraws the whole popup window, and dots move in steps anyway.
    Timer {
      interval: 33
      running: root.running
      repeat: true
      onTriggered: curve.sample()
    }

    onColumnsChanged: sample()
    onRowsChanged: sample()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onLineColorChanged: requestPaint()
    onTopsChanged: requestPaint()

    onPaint: {
      const ctx = getContext("2d");
      ctx.reset();
      const left = Math.floor((width - columns * pitch + pitch - dot) / 2);
      const bottom = Math.round(height) - dot;
      const lit = curve.tops.split(" ").map(Number);

      // Squares: at 3px they read as dots, and they're cheaper to draw.
      // Every column keeps its bottom dot, so silence is a row of dots.
      ctx.fillStyle = Colors.alpha(lineColor, 0.35);
      for (let c = 0; c < columns; c++)
        for (let r = 0; r < lit[c]; r++)
          ctx.fillRect(left + c * pitch, bottom - r * pitch, dot, dot);
      ctx.fillStyle = lineColor;
      for (let c = 0; c < columns; c++)
        ctx.fillRect(left + c * pitch, bottom - lit[c] * pitch, dot, dot);
    }
  }
}
