import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// The bar's border, auto-hide and opacity.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: 20

    SettingsSection {
      title: "Appearance"
      description: "Border, auto-hide, and the opacity of the bar strip and its module plates."

      SettingRow {
        label: "Border"
        NToggle {
          checked: Settings.data.bar.showBorder
          onToggled: checked => Settings.data.bar.showBorder = checked
        }
        NSlider {
          Layout.preferredWidth: 140
          Layout.leftMargin: 10
          enabled: Settings.data.bar.showBorder
          opacity: enabled ? 1 : 0.4
          from: 1
          to: 4
          stepSize: 0.5
          value: Settings.data.bar.borderWidth
          onMoved: value => Settings.data.bar.borderWidth = value
        }
        NText {
          text: Settings.data.bar.borderWidth + "px"
          color: Colors.labelText
          size: NText.Size.BodySm
          opacity: Settings.data.bar.showBorder ? 1 : 0.4
        }
      }

      SettingRow {
        label: "Auto-hide"
        NToggle {
          checked: Settings.data.bar.autoHide
          onToggled: checked => Settings.data.bar.autoHide = checked
        }
        NText {
          text: "Show only when the pointer touches the bar's edge"
          color: Colors.labelText
          size: NText.Size.Caption
        }
      }

      SettingRow {
        label: "Background"
        NToggle {
          checked: Settings.data.bar.showBackground
          onToggled: checked => Settings.data.bar.showBackground = checked
        }
        NSlider {
          Layout.preferredWidth: 140
          Layout.leftMargin: 10
          enabled: Settings.data.bar.showBackground
          opacity: enabled ? 1 : 0.4
          from: 0.1
          to: 1
          stepSize: 0.05
          value: Settings.data.bar.barBackgroundOpacity
          onMoved: value => Settings.data.bar.barBackgroundOpacity = value
        }
        NText {
          text: Math.round(Settings.data.bar.barBackgroundOpacity * 100) + "%"
          color: Colors.labelText
          size: NText.Size.BodySm
          opacity: Settings.data.bar.showBackground ? 1 : 0.4
        }
      }

      SettingRow {
        label: "Module opacity"
        NSlider {
          Layout.preferredWidth: 140
          // Floating pill hides the group plates, so there is nothing for this to tint.
          enabled: !(Tokens.barPill && Settings.data.bar.groupSections)
          opacity: enabled ? 1 : 0.4
          from: 0.1
          to: 1
          stepSize: 0.05
          value: Settings.data.bar.backgroundOpacity
          onMoved: value => Settings.data.bar.backgroundOpacity = value
        }
        NText {
          text: Math.round(Settings.data.bar.backgroundOpacity * 100) + "%"
          color: Colors.labelText
          size: NText.Size.BodySm
          opacity: Tokens.barPill && Settings.data.bar.groupSections ? 0.4 : 1
        }
        NText {
          visible: Tokens.barPill && Settings.data.bar.groupSections
          text: "No module plates while floating"
          color: Colors.labelText
          size: NText.Size.Caption
        }
      }
    }
  }
}
