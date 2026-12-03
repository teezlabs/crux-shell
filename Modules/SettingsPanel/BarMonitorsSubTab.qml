import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Which screens show the bar, and per-screen position overrides.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: 20

    SettingsSection {
      title: "Monitors"
      description: "Which screens show the bar. Off on every monitor = show on all."

      ColumnLayout {
        spacing: 10

        Repeater {
          model: Quickshell.screens

          delegate: RowLayout {
            required property var modelData
            readonly property bool enabled_: Settings.data.bar.monitors.length === 0 || Settings.data.bar.monitors.includes(modelData.name)
            spacing: 10

            NToggle {
              checked: parent.enabled_
              onToggled: {
                var list = Settings.data.bar.monitors.slice();
                var name = parent.modelData.name;
                if (list.length === 0) {
                  // Currently "all" — clicking one means "only the others".
                  var all = [];
                  for (var i = 0; i < Quickshell.screens.length; i++)
                    if (Quickshell.screens[i].name !== name)
                      all.push(Quickshell.screens[i].name);
                  Settings.data.bar.monitors = all;
                } else {
                  var idx = list.indexOf(name);
                  if (idx >= 0)
                    list.splice(idx, 1);
                  else
                    list.push(name);
                  if (list.length === Quickshell.screens.length)
                    list = [];
                  Settings.data.bar.monitors = list;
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
      }
    }

    SettingsSection {
      title: "Per-monitor position override"
      description: "Give a specific monitor its own bar edge, different from the default on the Layout subtab."

      ColumnLayout {
        spacing: 12

        Repeater {
          model: Quickshell.screens

          delegate: ColumnLayout {
            id: overrideRow
            required property var modelData
            readonly property string screenName: modelData.name
            readonly property bool isCustom: Settings.hasPositionOverride(screenName)
            spacing: 6

            RowLayout {
              spacing: 10

              NToggle {
                checked: overrideRow.isCustom
                onToggled: {
                  if (overrideRow.isCustom) {
                    Settings.setScreenOverride(overrideRow.screenName, "enabled", false);
                  } else {
                    Settings.setScreenOverride(overrideRow.screenName, "position", Settings.getBarPositionForScreen(overrideRow.screenName));
                    Settings.setScreenOverride(overrideRow.screenName, "enabled", true);
                  }
                }
              }

              NText {
                text: overrideRow.screenName + " — custom position"
                color: Colors.surfaceText
                size: NText.Size.BodySm
              }
            }

            NSegmented {
              visible: overrideRow.isCustom
              Layout.leftMargin: 46
              model: ["top", "bottom", "left", "right"]
              currentKey: Settings.getBarPositionForScreen(overrideRow.screenName)
              tileWidth: 64
              tileHeight: 26
              onSelected: key => Settings.setScreenOverride(overrideRow.screenName, "position", key)
            }
          }
        }
      }
    }

    Item {
      Layout.preferredHeight: 4
    }
  }
}
