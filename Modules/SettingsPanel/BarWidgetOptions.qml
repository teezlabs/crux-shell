import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Options stored on one bar widget's own entry; the defaults match the widget files.
ColumnLayout {
  id: root

  property var widget: ({})
  signal changed(var patch)

  readonly property string kind: root.widget.id || ""

  Layout.fillWidth: true
  Layout.leftMargin: Tokens.spaceLg
  spacing: Tokens.spaceLg

  component Field: SettingRow {
    id: field
    property string key: ""
    property string hint: ""
    visible: root.kind === "CustomButton"

    FlatTextInput {
      Layout.fillWidth: true
      height: 28
      text: root.widget[field.key] || ""
      placeholderText: field.hint
      onEditingFinished: if (text !== (root.widget[field.key] || ""))
        root.changed({
                       [field.key]: text
                     })
    }
  }

  Field {
    label: "Icon"
    key: "icon"
    hint: "Any character"
  }
  Field {
    label: "Label"
    key: "label"
  }
  Field {
    label: "Left click"
    key: "leftCommand"
    hint: "Command to run"
  }
  Field {
    label: "Right click"
    key: "rightCommand"
    hint: "Command to run"
  }
  Field {
    label: "Live label"
    description: "Shows what this command prints"
    key: "textCommand"
    hint: "date +%H:%M"
  }
  SettingRow {
    visible: root.kind === "CustomButton" && !!root.widget.textCommand
    label: "Refresh every"
    NValueSlider {
      from: 1
      to: 60
      stepSize: 1
      sliderWidth: 160
      value: (root.widget.refreshMs || 3000) / 1000
      readoutText: Math.round((root.widget.refreshMs || 3000) / 1000) + "s"
      onMoved: value => root.changed({
                                       "refreshMs": Math.round(value) * 1000
                                     })
    }
  }

  SettingRow {
    visible: root.kind === "Spacer"
    label: "Width"
    NValueSlider {
      from: 0
      to: 200
      stepSize: 2
      sliderWidth: 160
      value: root.widget.width !== undefined ? root.widget.width : 16
      readoutText: (root.widget.width !== undefined ? root.widget.width : 16) + "px"
      onMoved: value => root.changed({
                                       "width": Math.round(value)
                                     })
    }
  }

  SettingRow {
    visible: root.kind === "Tray"
    label: "Drawer"
    description: "Tuck away icons that aren't pinned"
    FlatToggle {
      checked: root.widget.drawer !== false
      onToggled: checked => root.changed({
                                           "drawer": checked
                                         })
    }
  }
  SettingRow {
    visible: root.kind === "Tray"
    label: "Hide inactive icons"
    FlatToggle {
      checked: root.widget.hidePassive === true
      onToggled: checked => root.changed({
                                           "hidePassive": checked
                                         })
    }
  }
}
