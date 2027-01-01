import QtQuick
import qs.Commons

// Dot-matrix readout on a 5x7 grid. Draws only the characters in `_glyphs`: digits, minus and degree.
Canvas {
  id: root

  property string text: ""
  property color color: Colors.surfaceText
  property int pitch: Math.ceil(Tokens.titleSize / 7)

  readonly property var _glyphs: ({
      "0": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
      "1": ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
      "2": ["01110", "10001", "00001", "00010", "00100", "01000", "11111"],
      "3": ["11110", "00001", "00001", "01110", "00001", "00001", "11110"],
      "4": ["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
      "5": ["11111", "10000", "11110", "00001", "00001", "10001", "01110"],
      "6": ["01110", "10000", "10000", "11110", "10001", "10001", "01110"],
      "7": ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
      "8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"],
      "9": ["01110", "10001", "10001", "01111", "00001", "00001", "01110"],
      "-": ["000", "000", "000", "111", "000", "000", "000"],
      "°": ["010", "101", "010", "000", "000", "000", "000"]
    })
  readonly property var _shown: Array.from(root.text).map(c => root._glyphs[c]).filter(g => g)

  implicitWidth: Math.max(0, root._shown.reduce((cols, g) => cols + g[0].length + 1, -1)) * root.pitch
  implicitHeight: 7 * root.pitch

  on_ShownChanged: requestPaint()
  onColorChanged: requestPaint()
  onPitchChanged: requestPaint()
  onPaint: {
    const ctx = getContext("2d");
    ctx.reset();
    ctx.fillStyle = root.color;
    const d = root.pitch - 1;
    let left = 0;
    for (const glyph of root._shown) {
      glyph.forEach((row, y) => {
        for (let x = 0; x < row.length; x++) {
          if (row[x] === "1") {
            ctx.beginPath();
            ctx.ellipse((left + x) * root.pitch, y * root.pitch, d, d);
            ctx.fill();
          }
        }
      });
      left += glyph[0].length + 1;
    }
  }
}
