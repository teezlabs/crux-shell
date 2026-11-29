import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets
import qs.Modules.Popups
import qs.Services
import "../../../Commons/Oklch.js" as Oklch

// Hue brightness and colour control; bridge pairing lives in Settings > Hue.
ColumnLayout {
  id: root

  // Bound to the card's `shown`; opening re-reads what the lights actually show.
  property bool active: false
  onActiveChanged: if (active)
    Hue.refreshGroup(root.group)

  spacing: Tokens.spaceLg

  readonly property var group: Hue.selectedGroup
  readonly property real brightness01: group ? group.brightness01 : 0

  PopupHeader {
    title: "HUE"
    meta: root.group ? root.group.name : ""
  }

  NText {
    visible: !Hue.paired
    text: "Not paired — configure in Settings → Hue."
    color: Colors.labelText
    size: NText.Size.BodySm
    wrapMode: Text.WordWrap
    Layout.fillWidth: true
  }

  NText {
    visible: Hue.paired && !root.group
    text: "No room/zone selected — pick one in Settings → Hue."
    color: Colors.labelText
    size: NText.Size.BodySm
    wrapMode: Text.WordWrap
    Layout.fillWidth: true
  }

  RowLayout {
    Layout.fillWidth: true
    spacing: 10
    visible: Hue.paired && root.group !== null

    NToggle {
      checked: !!(root.group && root.group.on)
      onToggled: checked => {
                   if (root.group)
                   root.group.setOn(checked);
                 }
    }

    NSlider {
      Layout.fillWidth: true
      from: 0
      to: 1
      value: root.brightness01
      stepSize: 0.01
      onMoved: value => {
                 if (root.group)
                 root.group.setBrightness(value);
               }
    }

    NText {
      text: root.group ? Math.round(root.brightness01 * 100) + "%" : ""
      color: Colors.labelText
      size: NText.Size.BodySm
      Layout.preferredWidth: 34
    }
  }

  // The lights' colour right now, then colours that go with the current theme: primary, tertiary, and harmonies of
  // the primary hue, rotated in OKLCH. Each is shown at full HSV saturation, the purest version of its hue, and the
  // lamp gets it as exact xy.
  readonly property var themeSwatches: {
    const p = Oklch.fromHex(Colors.primary.toString());
    const t = Oklch.fromHex(Colors.tertiary.toString());
    const vivid = h => Oklch.pure(Oklch.toHex(0.72, 0.15, (h + 360) % 360));
    const at = (dh, label) => ({
          "color": vivid(p.H + dh),
          "label": label
        });
    return [
      {
        "color": vivid(p.H),
        "label": "Primary"
      },
      {
        "color": vivid(t.H),
        "label": "Tertiary"
      },
      at(-30, "Neighbour"),
      at(30, "Neighbour"),
      at(120, "Triad"),
      at(240, "Triad"),
      at(180, "Complement")
    ];
  }

  // Same xy as what the lights show (lightness doesn't reach the bulb).
  function matchesLight(c) {
    if (!root.group)
      return false;
    const a = Hue.rgbToXy(c);
    const b = Hue.rgbToXy(root.group.lightColor);
    return Math.abs(a[0] - b[0]) < 0.01 && Math.abs(a[1] - b[1]) < 0.01;
  }

  ColumnLayout {
    Layout.fillWidth: true
    visible: Hue.paired && root.group !== null
    spacing: Tokens.spaceSm

    NText {
      text: "COLOUR"
      tracking: true
      size: NText.Size.LabelXs
      color: Colors.labelText
    }

    Flow {
      Layout.fillWidth: true
      spacing: Tokens.spaceSm

      // What the lights show now, read from the bridge when the popup opens.
      Item {
        width: 40
        height: 26

        Chamfer {
          anchors.fill: parent
          chamferSize: Tokens.chamferIcon
          cutTopRight: true
          cutBottomLeft: true
          fillColor: root.group ? root.group.lightColor : Colors.surfaceContainerHigh
          strokeColor: Colors.surfaceText
          strokeWidth: Tokens.borderMarker
        }
        NText {
          anchors.centerIn: parent
          text: "NOW"
          tracking: true
          size: NText.Size.LabelXs
          font.weight: Font.DemiBold
          color: root.group && root.group.lightColor.hslLightness > 0.6 ? Colors.surface : Colors.surfaceText
        }
      }

      Rectangle {
        width: Tokens.borderDivider
        height: 26
        color: Colors.outlineVariant
      }

      Repeater {
        model: root.themeSwatches

        Item {
          id: swatch
          required property var modelData
          readonly property color c: modelData.color
          readonly property bool current: root.matchesLight(swatch.c)
          width: 26
          height: 26

          Chamfer {
            anchors.fill: parent
            chamferSize: Tokens.chamferIcon
            cutTopRight: true
            cutBottomLeft: true
            fillColor: swatch.c
            strokeColor: swatch.current || swatchHover.hovered ? Colors.surfaceText : Colors.outline
            strokeWidth: swatch.current ? Tokens.borderMarker : Tokens.borderModule
          }

          HoverHandler {
            id: swatchHover
            cursorShape: Qt.PointingHandCursor
            onHoveredChanged: hovered ? TooltipService.show(swatch, swatch.modelData.label) : TooltipService.hide()
          }
          TapHandler {
            onTapped: {
              if (root.group)
                root.group.setColor(swatch.c);
            }
          }
        }
      }
    }
  }
}
