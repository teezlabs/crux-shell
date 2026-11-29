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
  // the primary hue, kept bright and saturated enough to read on a bulb.
  readonly property var themeSwatches: {
    const p = Oklch.fromHex(Colors.primary.toString());
    const t = Oklch.fromHex(Colors.tertiary.toString());
    const C = Math.max(0.15, p.C * 1.3);
    const at = (dh, label) => ({
          "color": Oklch.toHex(0.75, C, (p.H + dh + 360) % 360),
          "label": label
        });
    return [
      {
        "color": Oklch.toHex(0.78, Math.max(0.12, p.C * 1.2), p.H),
        "label": "Primary"
      },
      {
        "color": Oklch.toHex(0.78, Math.max(0.12, t.C * 1.2), t.H),
        "label": "Tertiary"
      },
      at(-30, "Neighbour"),
      at(30, "Neighbour"),
      at(120, "Triad"),
      at(240, "Triad"),
      at(180, "Complement")
    ];
  }

  // Same hue and saturation as what the lights show (lightness doesn't reach the bulb).
  function matchesLight(c) {
    if (!root.group)
      return false;
    const l = root.group.lightColor;
    const dh = Math.abs(c.hsvHue - l.hsvHue);
    return Math.min(dh, 1 - dh) < 0.015 && Math.abs(c.hsvSaturation - l.hsvSaturation) < 0.08;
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
