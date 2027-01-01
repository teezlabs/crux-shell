import QtQuick
import qs.Commons
import qs.Services

// FFT bands from SpectrumService drawn like the weather curve: columns of dots, or a smooth line over a fading fill. Holds cava only while `running`.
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
    readonly property bool dotted: Settings.data.controlCenter.dotted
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
      running: root.running && curve.dotted
      repeat: true
      onTriggered: curve.sample()
    }

    onColumnsChanged: sample()
    onRowsChanged: sample()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onLineColorChanged: requestPaint()
    onTopsChanged: requestPaint()
    onDottedChanged: {
      sample();
      requestPaint();
    }

    Connections {
      target: SpectrumService
      enabled: root.running && !curve.dotted
      function onValuesChanged() {
        curve.requestPaint();
      }
    }

    onPaint: {
      const ctx = getContext("2d");
      ctx.reset();
      if (dotted)
        paintDots(ctx);
      else
        paintLine(ctx);
    }

    function paintLine(ctx) {
      // Neighbouring bands averaged in pairs, so the markers sit about as far apart as the weather curve's.
      const raw = SpectrumService.values || [];
      const v = [];
      for (let i = 0; i + 1 < raw.length; i += 2)
        v.push((raw[i] + raw[i + 1]) / 2);
      if (v.length < 2)
        v.splice(0, v.length, 0, 0);
      // Room above for the line and markers at full level.
      const top = 3;
      const bottom = height - 1;
      const step = width / v.length;
      const pts = v.map((level, i) => [step * (i + 0.5), bottom - (bottom - top) * Math.max(0, Math.min(1, level))]);

      const path = () => {
        ctx.moveTo(0, pts[0][1]);
        ctx.lineTo(pts[0][0], pts[0][1]);
        for (let i = 1; i < pts.length; i++) {
          const mx = (pts[i - 1][0] + pts[i][0]) / 2;
          ctx.bezierCurveTo(mx, pts[i - 1][1], mx, pts[i][1], pts[i][0], pts[i][1]);
        }
        ctx.lineTo(width, pts[pts.length - 1][1]);
      };

      ctx.beginPath();
      path();
      ctx.lineTo(width, bottom);
      ctx.lineTo(0, bottom);
      ctx.closePath();
      const grad = ctx.createLinearGradient(0, top, 0, bottom);
      grad.addColorStop(0, Colors.alpha(lineColor, 0.35));
      grad.addColorStop(1, Colors.alpha(lineColor, 0));
      ctx.fillStyle = grad;
      ctx.fill();

      ctx.beginPath();
      path();
      ctx.strokeStyle = lineColor;
      ctx.lineWidth = 1.6;
      ctx.stroke();

      // Square markers: crux has no round shapes.
      ctx.fillStyle = lineColor;
      for (const p of pts)
        ctx.fillRect(p[0] - 1.5, p[1] - 1.5, 3, 3);
    }

    function paintDots(ctx) {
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
