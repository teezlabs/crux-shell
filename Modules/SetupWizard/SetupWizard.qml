import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import qs.Commons
import qs.Modules.SettingsPanel
import qs.Widgets

// First-run walkthrough made of the settings pages themselves. Every choice applies as it's made.
NPanelWindow {
  id: root

  popupName: "setupWizard"
  closeOnOutsideClick: false

  property int step: 0
  readonly property var steps: [
    {
      "title": "Welcome to crux",
      "note": "A few choices to make it yours. Each one applies straight away, and all of them are in Settings later.",
      "page": profile
    },
    {
      "title": "Wallpaper",
      "note": "Pick the folder your wallpapers are in, then choose one.",
      "page": wallpaper
    },
    {
      "title": "Colors",
      "note": "Take colors from the wallpaper.",
      "page": colors
    },
    {
      "title": "Bar position",
      "note": "Where the bar sits and how big it is.",
      "page": layout
    },
    {
      "title": "Bar style",
      "note": "How it looks.",
      "page": style
    },
    {
      "title": "Widgets",
      "note": "Drag to choose what goes on the bar.",
      "page": widgets
    },
    {
      "title": "Plugins",
      "note": "Extras you can turn on. All are off to begin with.",
      "page": plugins
    }
  ]

  // A first run opens it once, on the focused monitor.
  readonly property bool wanted: Settings.freshInstall && !!Hyprland.focusedMonitor && !!root.targetScreen && Hyprland.focusedMonitor.name === root.targetScreen.name
  property bool _offered: false
  onWantedChanged: root.offer()
  Component.onCompleted: root.offer()
  function offer(): void {
    if (root.wanted && !root._offered) {
      root._offered = true;
      root.visible = true;
    }
  }
  onVisibleChanged: if (!root.visible)
    root.step = 0

  Component {
    id: profile
    UsersTab {
      accounts: false
    }
  }
  Component {
    id: wallpaper
    WallpaperLibrarySubTab {}
  }
  Component {
    id: colors
    WallpaperThemeSubTab {}
  }
  Component {
    id: layout
    BarLayoutSubTab {}
  }
  Component {
    id: style
    BarAppearanceSubTab {}
  }
  Component {
    id: widgets
    BarWidgetsSubTab {
      screenName: root.targetScreen ? root.targetScreen.name : ""
    }
  }
  Component {
    id: plugins
    PluginsInstalledSubTab {}
  }

  Item {
    anchors.centerIn: parent
    width: Math.min(parent.width - Tokens.spaceXl * 2, 860)
    height: Math.min(parent.height - Tokens.spaceXl * 2, 760)

    NPlate {
      anchors.fill: parent
      chamferSize: Tokens.chamferPanel
      fillColor: Colors.alpha(Colors.barSurface, Tokens.panelOpacity)
      strokeColor: Colors.panelLine
      strokeWidth: Tokens.borderPanel
      shadow: true
      rimLight: true
    }

    MouseArea {
      anchors.fill: parent
    }

    ColumnLayout {
      anchors.fill: parent
      anchors.margins: Tokens.spaceXl * 2
      spacing: Tokens.spaceXl

      NText {
        text: root.steps[root.step].title
        size: NText.Size.Title
        font.pixelSize: Math.round(Tokens.titleSize * 0.75)
      }
      NText {
        Layout.fillWidth: true
        text: root.steps[root.step].note
        color: Colors.hintText
        size: NText.Size.Body
        wrapMode: Text.WordWrap
      }

      Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true

        Loader {
          anchors.fill: parent
          active: root.visible
          sourceComponent: root.steps[root.step].page
        }
      }

      RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spaceMd

        NButton {
          text: "Skip setup"
          onClicked: root.close()
        }
        NText {
          Layout.fillWidth: true
          horizontalAlignment: Text.AlignHCenter
          text: (root.step + 1) + " of " + root.steps.length
          color: Colors.hintText
          size: NText.Size.Body
        }
        NButton {
          text: "Back"
          enabled: root.step > 0
          onClicked: root.step--
        }
        NButton {
          text: root.step === root.steps.length - 1 ? "Finish" : "Next"
          variant: "accent"
          onClicked: root.step === root.steps.length - 1 ? root.close() : root.step++
        }
      }
    }
  }
}
