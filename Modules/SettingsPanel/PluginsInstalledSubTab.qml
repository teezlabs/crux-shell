import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets
import qs.Services

// The included plugins with their switches, then those found in pluginsDir, with load errors, so a bad manifest doesn't fail silently.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  signal navigate(string tab, string page)

  function ids(included: bool): var {
    return Object.keys(Plugins.entries).filter(id => !!Plugins.entries[id].included === included);
  }

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

  SettingsSection {
    title: "Included with crux"

    Repeater {
      model: root.ids(true)

      delegate: SettingRow {
        required property string modelData
        readonly property var entry: Plugins.entries[modelData]
        label: entry.label
        description: entry.description

        FlatButton {
          visible: Plugins.has(modelData, "settings")
          text: "Settings"
          onClicked: root.navigate("plugins", "plugin:" + modelData)
        }
        FlatToggle {
          checked: Plugins.isEnabled(modelData)
          onToggled: checked => Plugins.setEnabled(modelData, checked)
        }
      }
    }
  }

  SettingsSection {
    title: "Plugin folder"
    description: "For plugins you make or copy in yourself. The docs explain what goes in one."

    RowLayout {
      Layout.fillWidth: true
      spacing: 10

      NText {
        text: Plugins.pluginsDir
        color: Colors.surfaceText
        size: NText.Size.BodyLg
        elide: Text.ElideMiddle
        Layout.fillWidth: true
      }

      FlatButton {
        height: 28
        text: "Rescan"
        onClicked: Plugins.rescan()
      }
    }
  }

  SettingsSection {
    title: "Your plugins"

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 4

      Repeater {
        model: root.ids(false)

        delegate: Item {
          id: row
          required property string modelData
          readonly property var entry: Plugins.entries[modelData]
          Layout.fillWidth: true
          height: 36

          Chamfer {
            anchors.fill: parent
            chamferSize: Tokens.chamferIcon
            cutTopRight: true
            cutBottomLeft: true
            fillColor: Colors.alpha(row.entry.error ? Colors.error : Colors.primary, 0.1)
          }

          RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 10

            Text {
              text: row.entry.error ? "✕" : "✓"
              color: row.entry.error ? Colors.error : Colors.primary
              font.pixelSize: Tokens.bodySize
            }

            NText {
              text: row.entry.label || row.modelData
              color: Colors.surfaceText
              size: NText.Size.BodyLg
              Layout.preferredWidth: 140
              elide: Text.ElideRight
            }

            NText {
              text: row.entry.error ? row.entry.error : row.entry.dir
              color: Colors.hintText
              size: NText.Size.Body
              elide: Text.ElideMiddle
              Layout.fillWidth: true
            }

            // Its background service; everything else runs only when used.
            FlatToggle {
              visible: !row.entry.error && row.entry.slots.indexOf("service") !== -1
              checked: Plugins.isEnabled(row.modelData)
              onToggled: checked => Plugins.setEnabled(row.modelData, checked)
            }
          }
        }
      }

      NText {
        visible: root.ids(false).length === 0
        text: "No plugins found."
        color: Colors.hintText
        size: NText.Size.BodyLg
      }

      NText {
        visible: Plugins.lastScanError !== ""
        text: Plugins.lastScanError
        color: Colors.error
        size: NText.Size.Body
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
      }
    }
  }
  }
}
