import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets
import qs.Services

NScrollView {
  id: root
  contentHeight: col.implicitHeight

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

    SettingsSection {
      description: "Cleared when crux restarts."

    SettingRow {
      label: "History limit"
      NValueSlider {
        from: 5
        to: 200
        stepSize: 5
        value: Settings.data.notifications.historyLimit
        sliderWidth: 200
        readoutText: Settings.data.notifications.historyLimit + " entries"
        onMoved: value => Settings.data.notifications.historyLimit = value
      }
    }
  }

  SettingsSection {
    title: "History"
    description: Notifs.history.length + " stored"

    RowLayout {
      Layout.fillWidth: true

      Item {
        Layout.fillWidth: true
      }

      NText {
        tracking: true
        visible: Notifs.history.length > 0
        text: "CLEAR ALL"
        color: Colors.error
        size: NText.Size.Caption

        HoverHandler {
          cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
          onTapped: Notifs.clearHistory()
        }
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      spacing: 4

      NText {
        visible: Notifs.history.length === 0
        text: "No notifications yet"
        color: Colors.hintText
        size: NText.Size.BodyLg
      }

      Repeater {
        model: Notifs.history.slice(0, 20)

        delegate: Rectangle {
          id: rowItem
          required property var modelData
          Layout.fillWidth: true
          height: 30
          color: rowHover.hovered ? Colors.flatFill : "transparent"

          RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            spacing: 8

            NText {
              tracking: true
              text: (rowItem.modelData.appName || "").toUpperCase()
              color: Colors.hintText
              size: NText.Size.Caption
              Layout.preferredWidth: 110
              elide: Text.ElideRight
            }

            NText {
              text: rowItem.modelData.summary || ""
              color: Colors.surfaceText
              size: NText.Size.BodyLg
              elide: Text.ElideRight
              Layout.fillWidth: true
            }

            Text {
              text: "×"
              color: Colors.hintText
              font.pixelSize: Tokens.bodyLgSize

              HoverHandler {
                cursorShape: Qt.PointingHandCursor
              }
              TapHandler {
                onTapped: Notifs.removeFromHistory(rowItem.modelData.id)
              }
            }
          }

          HoverHandler {
            id: rowHover
          }
        }
      }

      NText {
        visible: Notifs.history.length > 20
        text: "+ " + (Notifs.history.length - 20) + " more — open the bar's notification history icon to see all"
        color: Colors.hintText
        size: NText.Size.Body
      }
    }
  }

    Item {
      Layout.fillHeight: true
    }
  }
}
