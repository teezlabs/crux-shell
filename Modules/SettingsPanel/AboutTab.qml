import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// About tab: shell/path/commit info. Git metadata read live, not hardcoded.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  // Asks the window to make way for the release notes.
  signal openWhatsNew
  signal openSetup

  property string commitHash: "…"
  property string commitDate: "…"
  property string qsVersion: "…"

  // Written by packaging/PKGBUILD: an installed crux has no .git to ask.
  readonly property string packageVersion: versionFile.text().trim()

  FileView {
    id: versionFile
    path: Quickshell.shellDir + "/version"
    blockLoading: true
    printErrors: false
  }

  Process {
    id: hashProc
    command: ["git", "-C", Quickshell.shellDir, "rev-parse", "--short", "HEAD"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.commitHash = text.trim() || "unknown"
    }
  }

  Process {
    id: dateProc
    command: ["git", "-C", Quickshell.shellDir, "log", "-1", "--format=%cd", "--date=short"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.commitDate = text.trim() || "unknown"
    }
  }

  Process {
    id: versionProc
    command: ["qs", "--version"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.qsVersion = text.trim() || "unknown"
    }
  }

  Component.onCompleted: {
    versionProc.running = true;
    if (packageVersion !== "")
      return;
    hashProc.running = true;
    dateProc.running = true;
  }

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

  SettingsSection {
    title: "crux"
    description: "A Quickshell desktop for Hyprland."

    GridLayout {
      Layout.fillWidth: true
      columns: 2
      columnSpacing: 16
      rowSpacing: 8

      NText {
        Layout.alignment: Qt.AlignTop
        text: root.packageVersion !== "" ? "Version" : "Commit"
        color: Colors.hintText
        size: NText.Size.BodyLg
      }
      NText {
        Layout.fillWidth: true
        text: root.packageVersion || root.commitHash + " (" + root.commitDate + ")"
        color: Colors.surfaceText
        size: NText.Size.BodyLg
        wrapMode: Text.WrapAnywhere
      }

      NText {
        Layout.alignment: Qt.AlignTop
        text: "Config dir"
        color: Colors.hintText
        size: NText.Size.BodyLg
      }
      NText {
        Layout.fillWidth: true
        text: Quickshell.shellDir
        color: Colors.surfaceText
        size: NText.Size.BodyLg
        wrapMode: Text.WrapAnywhere
      }

      NText {
        Layout.alignment: Qt.AlignTop
        text: "Settings file"
        color: Colors.hintText
        size: NText.Size.BodyLg
      }
      NText {
        Layout.fillWidth: true
        text: Settings.settingsFile
        color: Colors.surfaceText
        size: NText.Size.BodyLg
        wrapMode: Text.WrapAnywhere
      }

      NText {
        Layout.alignment: Qt.AlignTop
        text: "Quickshell"
        color: Colors.hintText
        size: NText.Size.BodyLg
      }
      NText {
        Layout.fillWidth: true
        text: root.qsVersion
        color: Colors.surfaceText
        size: NText.Size.BodyLg
        wrapMode: Text.WrapAnywhere
      }
    }

    NButton {
      text: "What's new"
      onClicked: root.openWhatsNew()
    }

    NButton {
      text: "Run setup again"
      onClicked: root.openSetup()
    }
  }
  }
}
