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
    spacing: Tokens.spaceXl * 2

    SettingsSection {

      SettingRow {
        label: "Border"
        description: Settings.data.bar.showBackground ? "" : "Needs the background on"
        FlatToggle {
          enabled: Settings.data.bar.showBackground
          opacity: enabled ? 1 : 0.4
          checked: Settings.data.bar.showBorder
          onToggled: checked => Settings.data.bar.showBorder = checked
        }
        FlatSlider {
          Layout.preferredWidth: 140
          Layout.leftMargin: 10
          enabled: Settings.data.bar.showBorder && Settings.data.bar.showBackground
          opacity: enabled ? 1 : 0.4
          from: 1
          to: 4
          stepSize: 0.5
          value: Settings.data.bar.borderWidth
          onMoved: value => Settings.data.bar.borderWidth = value
        }
        NText {
          text: Settings.data.bar.borderWidth + "px"
          color: Colors.hintText
          size: NText.Size.BodyLg
          opacity: Settings.data.bar.showBorder ? 1 : 0.4
        }
      }

      SettingRow {
        label: "Auto-hide"
        FlatToggle {
          checked: Settings.data.bar.autoHide
          onToggled: checked => Settings.data.bar.autoHide = checked
        }
        NText {
          text: "Show only when the pointer touches the bar's edge"
          color: Colors.hintText
          size: NText.Size.Body
        }
      }

      SettingRow {
        label: "Background"
        FlatToggle {
          checked: Settings.data.bar.showBackground
          onToggled: checked => Settings.data.bar.showBackground = checked
        }
        FlatSlider {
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
          color: Colors.hintText
          size: NText.Size.BodyLg
          opacity: Settings.data.bar.showBackground ? 1 : 0.4
        }
      }

      SettingRow {
        label: "Module opacity"
        FlatSlider {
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
          color: Colors.hintText
          size: NText.Size.BodyLg
          opacity: Tokens.barPill && Settings.data.bar.groupSections ? 0.4 : 1
        }
        NText {
          visible: Tokens.barPill && Settings.data.bar.groupSections
          text: "No module plates while floating"
          color: Colors.hintText
          size: NText.Size.Body
        }
      }
    }
  }
}
