import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Services
import qs.Widgets

// Saved looks: a card for each, tapped to apply.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

    SettingsSection {
      description: "A look is your wallpaper, colors and bar, saved together."

      SettingRow {
        label: "Save current look"

        NTextInput {
          id: nameInput
          Layout.preferredWidth: 200
          Layout.minimumWidth: 200
          Layout.maximumWidth: 200
          height: 28
          placeholderText: "Name"
          onAccepted: saveButton.save()
        }
        NButton {
          id: saveButton
          function save(): void {
            Looks.save(nameInput.text);
            nameInput.text = "";
          }
          enabled: nameInput.text.trim() !== ""
          text: "Save"
          variant: "accent"
          onClicked: save()
        }
      }

      Flow {
        Layout.fillWidth: true
        Layout.topMargin: Tokens.spaceLg
        spacing: Tokens.spaceLg

        Repeater {
          model: Looks.saved

          delegate: Item {
            id: card
            required property var modelData
            property bool confirming: false
            width: 230
            height: 196

            NPlate {
              anchors.fill: parent
              chamferSize: Tokens.chamferModule
              fillColor: cardHover.hovered ? Colors.flatHover : Colors.flatFill
            }
            HoverHandler {
              id: cardHover
              onHoveredChanged: if (!hovered)
                card.confirming = false
            }

            Item {
              id: preview
              x: Tokens.spaceMd
              y: Tokens.spaceMd
              width: parent.width - Tokens.spaceMd * 2
              height: 122

              Rectangle {
                anchors.fill: parent
                color: card.modelData.theme.surface
              }
              Image {
                anchors.fill: parent
                source: card.modelData.wallpaper.path ? "file://" + card.modelData.wallpaper.path : ""
                sourceSize.width: 440
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
              }
              Row {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                anchors.margins: Tokens.spaceSm
                Repeater {
                  model: ["surface", "surfaceContainerHigh", "primary", "tertiary"]
                  delegate: Rectangle {
                    required property string modelData
                    width: 18
                    height: 18
                    color: card.modelData.theme[modelData]
                  }
                }
              }
              HoverHandler {
                cursorShape: Qt.PointingHandCursor
              }
              TapHandler {
                onTapped: Looks.apply(card.modelData.name)
              }
            }

            ColumnLayout {
              anchors.top: preview.bottom
              anchors.left: preview.left
              anchors.right: preview.right
              anchors.topMargin: Tokens.spaceSm
              spacing: Tokens.spaceXs

              NText {
                Layout.fillWidth: true
                text: card.modelData.name
                size: NText.Size.BodyLg
                elide: Text.ElideRight
              }
              RowLayout {
                spacing: Tokens.spaceSm
                NButton {
                  text: "Apply"
                  implicitHeight: 26
                  horizontalPadding: 8
                  onClicked: Looks.apply(card.modelData.name)
                }
                NButton {
                  text: "Update"
                  implicitHeight: 26
                  horizontalPadding: 8
                  onClicked: Looks.save(card.modelData.name)
                }
                NButton {
                  text: card.confirming ? "Sure?" : "Delete"
                  variant: card.confirming ? "destructive" : "neutral"
                  implicitHeight: 26
                  horizontalPadding: 8
                  onClicked: {
                    if (card.confirming)
                      Looks.remove(card.modelData.name);
                    else
                      card.confirming = true;
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
