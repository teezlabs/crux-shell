import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Services
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Landing page: what crux is running, the live palette, the most-used switches and shortcuts into the other tabs.
NScrollView {
  id: root
  contentHeight: col.implicitHeight

  // Asks the window to open another tab (and optionally one of its subtabs).
  signal navigate(string tab, string subTab)
  // Asks the window to make way for the release notes.
  signal openWhatsNew

  readonly property string repoUrl: "https://github.com/teezlabs/crux-shell"
  property string commit: packageVersion === "" ? "…" : ""
  property string version: packageVersion

  readonly property string themeSource: {
    const preset = Settings.data.theme.colorScheme;
    const mode = Settings.data.theme.darkMode ? "dark" : "light";
    if (preset !== "")
      return preset + " preset, " + mode;
    return "From your wallpaper (" + Settings.data.wallpaper.matugenScheme.replace("scheme-", "") + "), " + mode;
  }

  // Written by packaging/PKGBUILD: an installed crux has no .git to ask.
  readonly property string packageVersion: versionFile.text().trim()

  FileView {
    id: versionFile
    path: Quickshell.shellDir + "/version"
    blockLoading: true
    printErrors: false
  }

  Process {
    id: commitProc
    command: ["git", "-C", Quickshell.shellDir, "log", "-1", "--format=%h · %cd", "--date=short"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.commit = text.trim() || "unknown"
    }
  }

  Process {
    id: versionProc
    command: ["git", "-C", Quickshell.shellDir, "describe", "--tags", "--abbrev=0"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.version = text.trim()
    }
  }

  Component.onCompleted: {
    if (packageVersion !== "")
      return;
    commitProc.running = true;
    versionProc.running = true;
  }

  ColumnLayout {
    id: col
    width: parent.width - 4
    spacing: Tokens.spaceXl * 2

    RowLayout {
      Layout.fillWidth: true
      Layout.topMargin: Tokens.spaceSm
      spacing: Tokens.spaceXl

      ArchLogo {
        Layout.preferredWidth: 40
        Layout.preferredHeight: 40
      }

      ColumnLayout {
        spacing: Tokens.spaceXs

        NText {
          text: "crux"
          size: NText.Size.Title
          color: Colors.surfaceText
        }
        NText {
          tracking: true
          text: ["SHARP BY DESIGN", root.version, root.commit].filter(s => s !== "").join(" · ").toUpperCase()
          size: NText.Size.Caption
          color: Colors.hintText
        }
      }
    }

    SettingsSection {
      title: "Theme"
      description: root.themeSource

      RowLayout {
        spacing: Tokens.spaceMd

        Repeater {
          model: [
            {
              "label": "Primary",
              "color": Colors.primary
            },
            {
              "label": "Container",
              "color": Colors.primaryContainer
            },
            {
              "label": "Tertiary",
              "color": Colors.tertiary
            },
            {
              "label": "Surface",
              "color": Colors.surfaceContainerHigh
            },
            {
              "label": "Error",
              "color": Colors.error
            }
          ]

          delegate: ColumnLayout {
            required property var modelData
            spacing: Tokens.spaceSm

            Chamfer {
              Layout.preferredWidth: 56
              Layout.preferredHeight: 32
              chamferSize: Tokens.chamferIcon
              cutTopRight: true
              cutBottomLeft: true
              fillColor: modelData.color
              strokeColor: Colors.outline
              strokeWidth: Tokens.borderModule
            }
            NText {
              tracking: true
              text: modelData.label.toUpperCase()
              size: NText.Size.Caption
              color: Colors.hintText
            }
          }
        }

        Item {
          Layout.fillWidth: true
        }

        FlatButton {
          text: "Wallpaper"
          onClicked: root.navigate("look", "library")
        }
        FlatButton {
          text: "Colors"
          onClicked: root.navigate("look", "presets")
        }
      }
    }

    SettingsSection {
      title: "Quick settings"

      SettingRow {
        label: "Dark mode"
        FlatToggle {
          checked: Matugen.darkMode
          onToggled: checked => Matugen.setDarkMode(checked)
        }
      }

      SettingRow {
        label: "Do not disturb"
        FlatToggle {
          checked: Settings.data.notifications.doNotDisturb
          onToggled: checked => Settings.data.notifications.doNotDisturb = checked
        }
      }

      SettingRow {
        label: "Floating bar"
        FlatToggle {
          checked: Settings.data.bar.floating
          onToggled: checked => Settings.data.bar.floating = checked
        }
      }
    }

    SettingsSection {
      title: "Jump to"

      GridLayout {
        Layout.fillWidth: true
        columns: 3
        rowSpacing: Tokens.spaceMd
        columnSpacing: Tokens.spaceMd

        Repeater {
          model: [
            {
              "label": "Bar layout",
              "tab": "bar",
              "subTab": "layout"
            },
            {
              "label": "Bar widgets",
              "tab": "bar",
              "subTab": "widgets"
            },
            {
              "label": "Fonts and scale",
              "tab": "look",
              "subTab": "interface"
            },
            {
              "label": "Notifications",
              "tab": "notifications",
              "subTab": "general"
            },
            {
              "label": "Lock screen",
              "tab": "lockPower",
              "subTab": "lockScreen"
            },
            {
              "label": "Idle",
              "tab": "lockPower",
              "subTab": "idle"
            },
            {
              "label": "Keybinds",
              "tab": "advanced",
              "subTab": "keybinds"
            },
            {
              "label": "Launcher",
              "tab": "launcher",
              "subTab": ""
            },
            {
              "label": "Plugins",
              "tab": "plugins",
              "subTab": "installed"
            }
          ]

          delegate: FlatButton {
            required property var modelData
            // Equal preferred widths so the three columns split the row evenly.
            Layout.preferredWidth: 1
            Layout.fillWidth: true
            text: modelData.label
            onClicked: root.navigate(modelData.tab, modelData.subTab)
          }
        }
      }
    }

    SettingsSection {
      title: "crux"
      description: "Restart reloads the whole shell."

      RowLayout {
        spacing: Tokens.spaceMd

        FlatButton {
          text: "Restart crux"
          variant: "accent"
          onClicked: Quickshell.execDetached([Quickshell.shellDir + "/bin/crux-restart"])
        }
        FlatButton {
          text: "What's new"
          onClicked: root.openWhatsNew()
        }
        FlatButton {
          text: "GitHub"
          onClicked: Qt.openUrlExternally(root.repoUrl)
        }
        FlatButton {
          text: "Report an issue"
          onClicked: Qt.openUrlExternally(root.repoUrl + "/issues/new")
        }
      }
    }
  }
}
