import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets
import qs.Modules.Popups
import "."
import "../../Commons/Oklch.js" as Oklch

// Hue brightness and colour control; bridge pairing lives in Settings > Plugins > Philips Hue.
ColumnLayout {
  id: root

  // Bound to the card's `shown`; opening re-reads what the lights actually show.
  property bool active: false
  onActiveChanged: if (active)
    HueBridge.refreshGroup(root.group)

  spacing: Tokens.spaceLg

  readonly property var group: HueBridge.selectedGroup
  readonly property real brightness01: group ? group.brightness01 : 0

  PopupHeader {
    title: "HUE"
    meta: root.group ? root.group.name : ""
  }

  NText {
    visible: !HueBridge.paired
    text: "Not paired — configure in Settings → Plugins → Philips Hue."
    color: Colors.labelText
    size: NText.Size.BodySm
    wrapMode: Text.WordWrap
    Layout.fillWidth: true
  }

  NText {
    visible: HueBridge.paired && !root.group
    text: "No room/zone selected — pick one in Settings → Plugins → Philips Hue."
    color: Colors.labelText
    size: NText.Size.BodySm
    wrapMode: Text.WordWrap
    Layout.fillWidth: true
  }

  RowLayout {
    Layout.fillWidth: true
    spacing: 10
    visible: HueBridge.paired && root.group !== null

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

  // The lights' colour right now, then four that sit with the current theme: primary, its two neighbouring hues
  // (±30° in OKLCH) and tertiary. Each is shown at full HSV saturation, as a bulb shows it, and sent as exact xy.
  readonly property var themeSwatches: {
    const p = Oklch.fromHex(Colors.primary.toString());
    const t = Oklch.fromHex(Colors.tertiary.toString());
    const vivid = h => Oklch.pure(Oklch.toHex(0.72, 0.15, (h + 360) % 360));
    return [
      {
        "color": vivid(p.H - 30),
        "label": "Near primary"
      },
      {
        "color": vivid(p.H),
        "label": "Primary"
      },
      {
        "color": vivid(p.H + 30),
        "label": "Near primary"
      },
      {
        "color": vivid(t.H),
        "label": "Tertiary"
      }
    ];
  }

  // Same xy as what the lights show (lightness doesn't reach the bulb).
  function matchesLight(c) {
    if (!root.group)
      return false;
    const a = HueBridge.rgbToXy(c);
    const b = HueBridge.rgbToXy(root.group.lightColor);
    return Math.abs(a[0] - b[0]) < 0.01 && Math.abs(a[1] - b[1]) < 0.01;
  }

  ColumnLayout {
    Layout.fillWidth: true
    visible: HueBridge.paired && root.group !== null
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
