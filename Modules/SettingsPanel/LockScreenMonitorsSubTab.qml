import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

    SettingsSection {
      title: "Show the password field on"
    description: "With none on, every monitor shows it. The others still lock."

    ColumnLayout {
      spacing: 10

      Repeater {
        model: Quickshell.screens

        delegate: RowLayout {
          required property var modelData
          readonly property bool enabled_: Settings.data.lockScreen.monitors.length === 0 || Settings.data.lockScreen.monitors.includes(modelData.name)
          spacing: 10

          FlatToggle {
            checked: parent.enabled_
            onToggled: {
              var list = Settings.data.lockScreen.monitors.slice();
              var name = parent.modelData.name;
              if (list.length === 0) {
                var all = [];
                for (var i = 0; i < Quickshell.screens.length; i++)
                  if (Quickshell.screens[i].name !== name)
                    all.push(Quickshell.screens[i].name);
                Settings.data.lockScreen.monitors = all;
              } else {
                var idx = list.indexOf(name);
                if (idx >= 0)
                  list.splice(idx, 1);
                else
                  list.push(name);
                if (list.length === Quickshell.screens.length)
                  list = [];
                Settings.data.lockScreen.monitors = list;
              }
            }
          }

          NText {
            text: modelData.name
            color: Colors.surfaceText
            size: NText.Size.BodySm
          }
        }
      }

      NText {
        visible: Quickshell.screens.length === 0
        text: "No monitors detected."
        color: Colors.labelText
        size: NText.Size.BodySm
      }
    }
  }

    Item {
      Layout.fillHeight: true
    }
  }
}
