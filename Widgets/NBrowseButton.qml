import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Qt.labs.folderlistmodel
import qs.Commons

// "Browse" for a path field: a small in-shell file browser. A system file dialog would open under the panel.
NButton {
  id: root

  // Picks a folder instead of a file.
  property bool folder: false
  property var nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.gif", "*.bmp"]
  // The field's current value; browsing starts there.
  property string path: ""

  signal picked(string path)

  readonly property string home: Quickshell.env("HOME") || "/"
  property string dir: root.home
  property bool hidden: false

  function url(p: string): string {
    // Encoded so that "#" or "?" in a name stays part of the path.
    return "file://" + p.split("/").map(encodeURIComponent).join("/");
  }

  text: "Browse"
  onClicked: {
    const p = root.path.startsWith("/") ? root.path : "";
    root.dir = (root.folder ? p : p.slice(0, p.lastIndexOf("/"))) || root.home;
    // Set on each click: the window is rebuilt every time it is shown, and a bound overlay goes stale.
    popup.parent = root.Overlay.overlay;
    popup.open();
  }

  function choose(p: string): void {
    popup.close();
    root.picked(p);
  }

  Popup {
    id: popup
    anchors.centerIn: parent
    width: 520
    height: 460
    modal: true
    padding: Tokens.spaceLg

    background: NPlate {
      chamferSize: Tokens.chamferPanel
      fillColor: Colors.surface
      strokeColor: Colors.panelLine
      strokeWidth: Tokens.borderPanel
    }

    ColumnLayout {
      anchors.fill: parent
      spacing: Tokens.spaceMd

      RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spaceMd

        NButton {
          text: "Up"
          enabled: root.dir !== "/"
          onClicked: root.dir = root.dir.slice(0, root.dir.lastIndexOf("/")) || "/"
        }
        NButton {
          text: "Home"
          onClicked: root.dir = root.home
        }
        NText {
          Layout.fillWidth: true
          text: root.dir
          elide: Text.ElideLeft
          color: Colors.hintText
          size: NText.Size.Body
        }
        NButton {
          text: "Hidden"
          variant: root.hidden ? "accent" : "neutral"
          onClicked: root.hidden = !root.hidden
        }
      }

      ListView {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {}

        NText {
          anchors.centerIn: parent
          visible: list.count === 0
          text: "No folders or images here"
          color: Colors.hintText
          size: NText.Size.Body
        }

        model: FolderListModel {
          folder: root.url(root.dir)
          showDirsFirst: true
          showHidden: root.hidden
          nameFilters: root.nameFilters
          caseSensitive: false
        }

        delegate: Item {
          id: entry
          required property string fileName
          required property string filePath
          required property bool fileIsDir
          width: list.width
          height: 40

          NPlate {
            anchors.fill: parent
            visible: hover.hovered
            fillColor: Colors.flatHover
          }
          RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Tokens.spaceMd
            spacing: Tokens.spaceMd

            Image {
              Layout.preferredWidth: 56
              Layout.preferredHeight: 34
              visible: !entry.fileIsDir
              source: entry.fileIsDir ? "" : root.url(entry.filePath)
              sourceSize.width: 112
              fillMode: Image.PreserveAspectCrop
              asynchronous: true
              clip: true
            }
            NText {
              Layout.fillWidth: true
              text: entry.fileIsDir ? entry.fileName + "/" : entry.fileName
              elide: Text.ElideRight
              color: entry.fileIsDir ? Colors.primary : Colors.surfaceText
              size: NText.Size.Body
            }
          }
          HoverHandler {
            id: hover
            cursorShape: Qt.PointingHandCursor
          }
          TapHandler {
            // In folder mode an image stands for the folder it is in.
            onTapped: entry.fileIsDir ? root.dir = entry.filePath : root.choose(root.folder ? root.dir : entry.filePath)
          }
        }
      }

      RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spaceMd

        Item {
          Layout.fillWidth: true
        }
        NButton {
          text: "Cancel"
          onClicked: popup.close()
        }
        NButton {
          visible: root.folder
          text: "Use this folder"
          variant: "accent"
          onClicked: root.choose(root.dir)
        }
      }
    }
  }
}
