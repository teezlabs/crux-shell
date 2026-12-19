import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.Commons
import qs.Modules.ControlCenter
import qs.Modules.SettingsPanel.Controls
import qs.Services
import qs.Widgets

// Settings panel; new pages go in the `tabs` model below and in SettingsContent.
NPanelWindow {
  id: root

  popupName: "settings"

  readonly property string screenName: screen ? screen.name : ""
  property string activeTab: "home"

  property string activePage: ""

  property string searchQuery: ""
  readonly property var searchResults: {
    if (root.searchQuery.trim() === "")
      return [];
    var hits = FuzzySort.go(root.searchQuery, searchIndex.entries, {
                               "keys": ["label", "keywords"],
                               "limit": 20,
                               "threshold": 0.3
                             });
    var out = [];
    for (var i = 0; i < hits.length; i++)
      out.push(hits[i].obj);
    return out;
  }

  // Without a page id this opens the group's first page.
  function goTo(tab, page) {
    const pages = (root.tabs.find(t => t.id === tab) || {}).pages || [];
    root.activePage = page || (pages.length > 0 ? pages[0].id : "");
    root.activeTab = tab;
  }

  function jumpToSearchHit(entry) {
    root.goTo(entry.tab, entry.subTab || "");
    root.searchQuery = "";
  }

  SettingsSearchIndex {
    id: searchIndex
  }

  // A focused text field takes a typed "/" first, so this only fires outside one.
  Shortcut {
    sequence: "/"
    enabled: root.visible
    onActivated: sidebar.focusSearch()
  }

  // Sidebar order, with a gap wherever `section` changes. A page's `title` replaces its label above the content.
  readonly property var tabs: [
    {
      "id": "home",
      "label": "Home",
      "section": "",
      "icon": "go-home",
      "pages": []
    },
    {
      "id": "look",
      "label": "Look",
      "section": "Personalize",
      "icon": "draw-brush",
      "pages": [
        { "id": "library", "label": "Wallpaper" },
        { "id": "theme", "label": "Wallpaper colors" },
        { "id": "presets", "label": "Color presets" },
        { "id": "interface", "label": "Fonts & corners" }
      ]
    },
    {
      "id": "bar",
      "label": "Bar",
      "section": "Personalize",
      "icon": "view-split-left-right",
      "pages": [
        { "id": "layout", "label": "Position & size", "title": "Bar position & size" },
        { "id": "appearance", "label": "Style", "title": "Bar style" },
        { "id": "widgets", "label": "Widgets", "title": "Bar widgets" },
        { "id": "monitors", "label": "Monitors", "title": "Bar monitors" }
      ]
    },
    {
      "id": "desktopWidgets",
      "label": "Desktop",
      "section": "Personalize",
      "icon": "widget-alternatives",
      "pages": [
        { "id": "general", "label": "Widgets", "title": "Desktop widgets" },
        { "id": "clock", "label": "Clock", "title": "Desktop clock" },
        { "id": "music", "label": "Music", "title": "Desktop music" },
        { "id": "weather", "label": "Weather", "title": "Desktop weather" }
      ]
    },
    {
      "id": "controlCenter",
      "label": "Control Center",
      "section": "Shell",
      "icon": "dashboard-show",
      "pages": [
        { "id": "cards", "label": "Cards", "title": "Control Center cards" },
        { "id": "buttons", "label": "Tiles & shortcuts" }
      ]
    },
    {
      "id": "launcher",
      "label": "Launcher & Clipboard",
      "section": "Shell",
      "icon": "view-grid",
      "pages": []
    },
    {
      "id": "notifications",
      "label": "Notifications",
      "section": "Shell",
      "icon": "notifications",
      "pages": [
        { "id": "general", "label": "Popups", "title": "Notification popups" },
        { "id": "duration", "label": "Duration", "title": "Notification duration" },
        { "id": "history", "label": "History", "title": "Notification history" },
        { "id": "osd", "label": "Volume overlay" }
      ]
    },
    {
      "id": "soundDisplay",
      "label": "Sound & Display",
      "section": "System",
      "icon": "audio-volume-high",
      "pages": [
        { "id": "volume", "label": "Volume" },
        { "id": "devices", "label": "Audio devices" },
        { "id": "media", "label": "Media player" },
        { "id": "brightness", "label": "Brightness" },
        { "id": "nightLight", "label": "Night light" }
      ]
    },
    {
      "id": "devices",
      "label": "Network & Devices",
      "section": "System",
      "icon": "network-wireless",
      "pages": [
        { "id": "wifi", "label": "Wi-Fi" },
        { "id": "bluetooth", "label": "Bluetooth" },
        { "id": "vpn", "label": "VPN" },
        { "id": "keyboard", "label": "Keyboard & scrolling" }
      ]
    },
    {
      "id": "lockPower",
      "label": "Lock & Power",
      "section": "System",
      "icon": "system-lock-screen",
      "pages": [
        { "id": "lockScreen", "label": "Lock screen" },
        { "id": "unlocking", "label": "Unlocking" },
        { "id": "lockMonitors", "label": "Lock monitors" },
        { "id": "idle", "label": "Idle" },
        { "id": "idleCommands", "label": "Idle commands" },
        { "id": "powerMenu", "label": "Power menu" }
      ]
    },
    {
      "id": "advanced",
      "label": "Advanced",
      "section": "System",
      "icon": "preferences-system",
      "pages": [
        { "id": "region", "label": "Region & units" },
        { "id": "keybinds", "label": "Keybinds" },
        { "id": "stats", "label": "System stats" },
        { "id": "updates", "label": "Updates" },
        { "id": "hooks", "label": "Hooks" },
        { "id": "hookCommands", "label": "Hook commands" }
      ]
    },
    {
      "id": "users",
      "label": "Users",
      "section": "System",
      "icon": "system-users",
      "pages": []
    },
    {
      "id": "plugins",
      "label": "Plugins",
      "section": "System",
      "icon": "plugins",
      "pages": [
        { "id": "installed", "label": "Installed", "title": "Plugins" },
        { "id": "available", "label": "Get plugins" },
        { "id": "sources", "label": "Sources", "title": "Plugin sources" }
      ].concat(Plugins.idsFor("settings").map(id => ({ "id": "plugin:" + id, "label": Plugins.labelFor(id) })))
    },
    {
      "id": "about",
      "label": "About",
      "section": "System",
      "icon": "help-about",
      "pages": []
    }
  ]

  // Ids openTab takes for what is now a page inside a group, so keybinds and scripts keep working.
  readonly property var tabAliases: ({
    "general": ["advanced", "region"],
    "appearance": ["look", "interface"],
    "wallpaper": ["look", "library"],
    "osd": ["notifications", "osd"],
    "audio": ["soundDisplay", "volume"],
    "display": ["soundDisplay", "brightness"],
    "connections": ["devices", "wifi"],
    "peripherals": ["devices", "keyboard"],
    "systemMonitor": ["advanced", "stats"],
    "updates": ["advanced", "updates"],
    "lockScreen": ["lockPower", "lockScreen"],
    "idle": ["lockPower", "idle"],
    "sessionMenu": ["lockPower", "powerMenu"],
    "hooks": ["advanced", "hooks"]
  })

  // NPanelWindow's IPC target and Popups.openTab both forward here.
  // Takes a group id, "group/page", or an alias.
  function openTab(tab) {
    const target = tabAliases[tab] || tab.split("/");
    goTo(target[0], target[1]);
    visible = true;
  }

  Item {
    id: card
    anchors.centerIn: parent
    width: 1040
    height: 800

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
      onClicked: {}
    }

    RowLayout {
      anchors.fill: parent
      spacing: 0

      // ---------------- Sidebar ----------------
      // Pinned with min and max (docs/qml-gotchas.md).
      SettingsSidebar {
        id: sidebar
        Layout.preferredWidth: 256
        Layout.minimumWidth: 256
        Layout.maximumWidth: 256
        Layout.fillHeight: true

        tabs: root.tabs
        searchResults: root.searchResults
        searchQuery: root.searchQuery
        activeTab: root.activeTab
        activePage: root.activePage
        onSearchQueryEdited: text => root.searchQuery = text
        onPageSelected: (tab, page) => root.goTo(tab, page)
        onJumpToSearchHit: entry => root.jumpToSearchHit(entry)
      }

      Rectangle {
        Layout.preferredWidth: Tokens.borderDivider
        Layout.fillHeight: true
        color: Colors.hairline
      }

      // ---------------- Content ----------------
      SettingsContent {
        Layout.fillWidth: true
        Layout.fillHeight: true

        tabs: root.tabs
        activeTab: root.activeTab
        activePage: root.activePage
        open: root.visible
        onNavigate: (tab, page) => root.goTo(tab, page)
        onCloseRequested: root.visible = false
        onOpenWhatsNew: {
          root.visible = false;
          Popups.open("whatsNew", root.targetScreen);
        }
        onOpenSetup: {
          root.visible = false;
          Popups.open("setupWizard", root.targetScreen);
        }
        targetScreen: root.targetScreen
        screenName: root.screenName
      }
    }
  }
}
