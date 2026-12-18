import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Registry sources; adding one fetches nothing until Available's Refresh.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  property string newUrl: ""
  property string newName: ""

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

    SettingsSection {
      title: "Add a source"
      description: "The address of a git repository that lists plugins."

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 8

        Item {
          Layout.fillWidth: true
          Layout.preferredHeight: 30

          Chamfer {
            anchors.fill: parent
            chamferSize: Tokens.chamferIcon
            cutTopRight: true
            cutBottomLeft: true
            fillColor: Colors.flatFill
            strokeColor: urlInput.activeFocus ? Colors.primary : "transparent"
            strokeWidth: Tokens.borderModule
          }

          NText {
            visible: urlInput.text === ""
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 8
            text: "https://github.com/user/crux-plugins"
            color: Colors.labelText
            size: NText.Size.BodySm
          }

          TextInput {
            id: urlInput
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            verticalAlignment: Text.AlignVCenter
            color: Colors.surfaceText
            font.family: Tokens.fontFamily
            font.pixelSize: Tokens.bodySmSize
            selectByMouse: true
            onTextChanged: root.newUrl = text
          }
        }
        RowLayout {
          Layout.fillWidth: true
          spacing: 8
          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 30

            Chamfer {
              anchors.fill: parent
              chamferSize: Tokens.chamferIcon
              cutTopRight: true
              cutBottomLeft: true
              fillColor: Colors.flatFill
              strokeColor: nameInput.activeFocus ? Colors.primary : "transparent"
              strokeWidth: Tokens.borderModule
            }

            NText {
              visible: nameInput.text === ""
              anchors.left: parent.left
              anchors.verticalCenter: parent.verticalCenter
              anchors.leftMargin: 8
              text: "Display name (optional)"
              color: Colors.labelText
              size: NText.Size.BodySm
            }

            TextInput {
              id: nameInput
              anchors.fill: parent
              anchors.leftMargin: 8
              anchors.rightMargin: 8
              verticalAlignment: Text.AlignVCenter
              color: Colors.surfaceText
              font.family: Tokens.fontFamily
              font.pixelSize: Tokens.bodySmSize
              selectByMouse: true
              onTextChanged: root.newName = text
            }
          }
          Item {
            width: addLabel.implicitWidth + 24
            height: 28

            Chamfer {
              anchors.fill: parent
              chamferSize: Tokens.chamferIcon
              cutTopRight: true
              cutBottomLeft: true
              fillColor: addHover.hovered ? Colors.flatHover : Colors.flatFill
            }
            NText {
              id: addLabel
              anchors.centerIn: parent
              text: "Add"
              color: Colors.primary
              size: NText.Size.BodySm
            }
            HoverHandler {
              id: addHover
              cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
              onTapped: {
                if (root.newUrl.trim() === "")
                  return;
                var list = Settings.data.plugins.sources.slice();
                list.push({
                  "url": root.newUrl.trim(),
                  "name": root.newName.trim() || root.newUrl.trim(),
                  "enabled": true
                });
                Settings.data.plugins.sources = list;
                root.newUrl = "";
                root.newName = "";
                urlInput.text = "";
                nameInput.text = "";
              }
            }
          }
        }
      }
    }

    SettingsSection {
      title: "Your sources"
      description: "Turn one off to hide its plugins without removing it."

      ColumnLayout {
        Layout.fillWidth: true
        spacing: 4

        Repeater {
          model: Settings.data.plugins.sources

          delegate: Item {
            id: srcRow
            required property var modelData
            required property int index
            Layout.fillWidth: true
            height: 40

            Chamfer {
              anchors.fill: parent
              chamferSize: Tokens.chamferIcon
              cutTopRight: true
              cutBottomLeft: true
              fillColor: Colors.flatFill
            }

            RowLayout {
              anchors.fill: parent
              anchors.leftMargin: 10
              anchors.rightMargin: 10
              spacing: 10

              ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                NText {
                  text: srcRow.modelData.name || srcRow.modelData.url
                  color: Colors.surfaceText
                  size: NText.Size.BodySm
                  elide: Text.ElideMiddle
                  Layout.fillWidth: true
                }
                NText {
                  text: srcRow.modelData.url
                  color: Colors.labelText
                  size: NText.Size.Caption
                  elide: Text.ElideMiddle
                  Layout.fillWidth: true
                }
              }

              FlatToggle {
                checked: srcRow.modelData.enabled !== false
                onToggled: checked => {
                  var list = Settings.data.plugins.sources.slice();
                  list[srcRow.index] = Object.assign({}, list[srcRow.index], {
                    "enabled": checked
                  });
                  Settings.data.plugins.sources = list;
                }
              }

              NText {
                tracking: true
                text: "REMOVE"
                color: Colors.error
                size: NText.Size.LabelXs
                HoverHandler {
                  cursorShape: Qt.PointingHandCursor
                }
                TapHandler {
                  onTapped: {
                    var list = Settings.data.plugins.sources.slice();
                    list.splice(srcRow.index, 1);
                    Settings.data.plugins.sources = list;
                  }
                }
              }
            }
          }
        }

        NText {
          visible: Settings.data.plugins.sources.length === 0
          text: "No sources yet."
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
