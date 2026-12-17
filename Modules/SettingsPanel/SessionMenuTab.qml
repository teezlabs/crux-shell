import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets
import qs.Modules.SessionMenu

// Which power menu actions show, and which need a confirming second tap.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  readonly property var allActions: ["Lock", "Suspend", "Logout", "Reboot", "Shutdown"]

  function toggleInList(listName, value) {
    var list = Settings.data.sessionMenu[listName].slice();
    var idx = list.indexOf(value);
    if (idx === -1)
      list.push(value);
    else
      list.splice(idx, 1);
    Settings.data.sessionMenu[listName] = list;
  }

  function rename(action, name) {
    const names = Object.assign({}, Settings.data.sessionMenu.actionNames);
    if (name === "")
      delete names[action];
    else
      names[action] = name;
    Settings.data.sessionMenu.actionNames = names;
  }

  // Rows read their entry by index, so an edit doesn't rebuild them and take the focus away. Removing one does rebuild them.
  property bool rebuilding: false

  function updateCustom(index, patch) {
    if (root.rebuilding)
      return;
    const list = Settings.data.sessionMenu.customActions.slice();
    list[index] = Object.assign({}, list[index], patch);
    Settings.data.sessionMenu.customActions = list;
  }

  function removeCustom(index) {
    const list = Settings.data.sessionMenu.customActions.slice();
    list.splice(index, 1);
    root.rebuilding = true;
    Settings.data.sessionMenu.customActions = list;
    root.rebuilding = false;
  }

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: 20

  SettingsSection {
    title: "Actions"
    description: "Which buttons appear in the power menu, what they're called, and which require a second tap before they run."

    ColumnLayout {
      spacing: 10
      Layout.fillWidth: true

      Repeater {
        model: root.allActions

        delegate: SettingRow {
          required property string modelData
          label: modelData

          NTextInput {
            Layout.preferredWidth: 130
            text: Settings.data.sessionMenu.actionNames[modelData] || ""
            placeholderText: "Rename"
            onEditingFinished: root.rename(modelData, text.trim())
          }

          RowLayout {
            spacing: 6
            NToggle {
              checked: Settings.data.sessionMenu.enabledActions.indexOf(modelData) !== -1
              onToggled: root.toggleInList("enabledActions", modelData)
            }
            NText {
              text: "shown"
              color: Colors.labelText
              size: NText.Size.Caption
            }
          }

          RowLayout {
            spacing: 6
            NToggle {
              checked: Settings.data.sessionMenu.confirmActions.indexOf(modelData) !== -1
              onToggled: root.toggleInList("confirmActions", modelData)
            }
            NText {
              text: "confirm"
              color: Colors.labelText
              size: NText.Size.Caption
            }
          }
        }
      }
    }
  }

  SettingsSection {
    title: "Custom actions"
    description: "Your own buttons, shown before Reboot. Each runs a shell command and needs a name and a command to appear. The key is one letter or digit the menu doesn't use yet."

    ColumnLayout {
      spacing: 10
      Layout.fillWidth: true

      Repeater {
        model: root.rebuilding ? 0 : Settings.data.sessionMenu.customActions.length

        delegate: RowLayout {
          id: customRow
          required property int index
          readonly property var entry: Settings.data.sessionMenu.customActions[index] || ({})
          Layout.fillWidth: true
          spacing: Tokens.spaceMd

          NTextInput {
            Layout.preferredWidth: 110
            text: customRow.entry.label || ""
            placeholderText: "Name"
            onEditingFinished: root.updateCustom(customRow.index, {
              "label": text.trim()
            })
          }
          NTextInput {
            Layout.preferredWidth: 42
            text: customRow.entry.key || ""
            placeholderText: "Key"
            inputItem.maximumLength: 1
            inputItem.validator: RegularExpressionValidator {
              regularExpression: /[A-Za-z0-9]?/
            }
            onEditingFinished: root.updateCustom(customRow.index, {
              "key": text.toUpperCase()
            })
          }
          NTextInput {
            Layout.fillWidth: true
            text: customRow.entry.command || ""
            placeholderText: "Command"
            onEditingFinished: root.updateCustom(customRow.index, {
              "command": text.trim()
            })
          }
          NToggle {
            checked: customRow.entry.confirm === true
            onToggled: checked => root.updateCustom(customRow.index, {
              "confirm": checked
            })
          }
          NText {
            text: "confirm"
            color: Colors.labelText
            size: NText.Size.Caption
          }
          NButton {
            text: "Remove"
            onClicked: root.removeCustom(customRow.index)
          }
        }
      }

      NButton {
        text: "Add action"
        onClicked: Settings.data.sessionMenu.customActions = Settings.data.sessionMenu.customActions.concat([
          {
            "label": "",
            "key": "",
            "command": "",
            "confirm": true
          }
        ])
      }
    }
  }

  SettingsSection {
    title: "Confirm window"
    description: "How long a \"confirm\" action stays armed after the first tap before it resets."

    SettingRow {
      label: "Duration"
      NValueSlider {
        from: 1000
        to: 5000
        stepSize: 250
        value: Settings.data.sessionMenu.confirmWindowMs
        sliderWidth: 160
        readoutText: (Settings.data.sessionMenu.confirmWindowMs / 1000).toFixed(2) + "s"
        onMoved: value => Settings.data.sessionMenu.confirmWindowMs = Math.round(value)
      }
    }
  }
  }
}
