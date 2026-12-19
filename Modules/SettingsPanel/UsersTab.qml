import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Services
import qs.Widgets

NScrollView {
  id: root
  contentHeight: col.implicitHeight

  // The wizard shows the profile only.
  property bool accounts: true
  // The account whose Delete was pressed once.
  property string armed: ""

  onVisibleChanged: {
    root.armed = "";
    if (root.visible)
      Users.refresh();
  }

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

    SettingsSection {
      title: "Your profile"

      SettingRow {
        label: "Picture"
        description: "Empty uses the Arch logo"

        Image {
          Layout.preferredWidth: 40
          Layout.preferredHeight: 40
          visible: Settings.data.general.avatarImage !== ""
          source: visible ? "file://" + Settings.data.general.avatarImage : ""
          sourceSize.width: 80
          sourceSize.height: 80
          fillMode: Image.PreserveAspectCrop
        }
        NTextInput {
          Layout.preferredWidth: 280
          text: Settings.data.general.avatarImage
          onEditingFinished: Settings.data.general.avatarImage = text
        }
        NBrowseButton {
          path: Settings.data.general.avatarImage
          onPicked: p => Settings.data.general.avatarImage = p
        }
      }

      SettingRow {
        label: "Full name"

        NTextInput {
          id: fullName
          Layout.preferredWidth: 280
          text: Users.mine ? Users.mine.fullName : ""
        }
        NButton {
          text: "Save"
          onClicked: Users.setFullName(fullName.text)
        }
      }

      SettingRow {
        label: "Computer name"

        NTextInput {
          id: hostName
          Layout.preferredWidth: 280
          text: Users.hostName
        }
        NButton {
          text: "Save"
          onClicked: Users.setHostName(hostName.text)
        }
      }
    }

    SettingsSection {
      visible: root.accounts
      title: "Accounts"
      description: "Each change asks for your password. Cancelling the prompt counts as a failed attempt, and three lock you out for 10 minutes."

      Repeater {
        model: Users.accounts

        delegate: SettingRow {
          id: row
          required property var modelData
          readonly property bool self: row.modelData.name === Users.me
          readonly property bool lastAdmin: row.modelData.admin && Users.adminCount < 2

          label: row.modelData.name + (row.self ? " (you)" : "")
          description: (row.modelData.admin ? "Administrator" : "Standard") + (row.modelData.fullName !== "" ? ", " + row.modelData.fullName : "")

          NButton {
            text: "Change password"
            enabled: !Users.busy
            onClicked: Users.changePassword(row.modelData.name)
          }
          NButton {
            text: row.modelData.admin ? "Remove admin" : "Make admin"
            enabled: !Users.busy && !row.lastAdmin
            onClicked: Users.setAdmin(row.modelData.name, !row.modelData.admin)
          }
          NButton {
            text: root.armed === row.modelData.name ? "Confirm delete" : "Delete"
            variant: "destructive"
            enabled: !Users.busy && !row.self && !row.lastAdmin
            onClicked: {
              if (root.armed !== row.modelData.name) {
                root.armed = row.modelData.name;
                return;
              }
              root.armed = "";
              Users.remove(row.modelData.name);
            }
          }
        }
      }

      SettingRow {
        label: "New account"
        description: "A terminal opens for its password. Deleting an account keeps its home folder."

        NTextInput {
          id: newName
          Layout.preferredWidth: 220
          placeholderText: "username"
        }
        NButton {
          text: "Add"
          variant: "accent"
          enabled: !Users.busy && Users.validName(newName.text)
          onClicked: {
            Users.addAccount(newName.text);
            newName.text = "";
          }
        }
      }
    }
  }
}
