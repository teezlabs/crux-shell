import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.Commons
import qs.Modules.ControlCenter
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Settings panel; new top-level tabs go in the `tabs` model below.
NPanelWindow {
  id: root

  popupName: "settings"

  readonly property string screenName: screen ? screen.name : ""
  property string activeTab: "home"

  // Search state. jumpSubTab is applied on change so later tab clicks aren't fought by a stale hit.
  property string searchQuery: ""
  property string jumpSubTab: ""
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

  // The sub-tab is set first: SettingsContent resets a tab to its first page when it opens with none.
  // Clearing it before that makes a repeat jump to the same sub-tab register as a change.
  function goTo(tab, subTab) {
    root.jumpSubTab = "";
    root.jumpSubTab = subTab;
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

  // Sidebar order; a header is drawn wherever `section` changes.
  readonly property var tabs: [
    {
      "id": "home",
      "label": "Home",
      "section": "",
      "icon": "go-home",
      "description": "Your theme at a glance, quick switches and shortcuts"
    },
    {
      "id": "look",
      "label": "Look",
      "section": "Personalize",
      "icon": "draw-brush",
      "description": "Wallpaper, colors, fonts and window corners"
    },
    {
      "id": "bar",
      "label": "Bar",
      "section": "Personalize",
      "icon": "view-split-left-right",
      "description": "Position, size and look of the bar, and the widgets on it"
    },
    {
      "id": "desktopWidgets",
      "label": "Desktop",
      "section": "Personalize",
      "icon": "widget-alternatives",
      "description": "Clock, music and weather cards on the desktop"
    },
    {
      "id": "controlCenter",
      "label": "Control Center",
      "section": "Shell",
      "icon": "dashboard-show",
      "description": "Toggle tiles, shortcut buttons and the weather and homelab cards"
    },
    {
      "id": "launcher",
      "label": "Launcher & Clipboard",
      "section": "Shell",
      "icon": "view-grid",
      "description": "App search, its prefixes, and clipboard history"
    },
    {
      "id": "notifications",
      "label": "Notifications",
      "section": "Shell",
      "icon": "notifications",
      "description": "Popups, how long they stay, history and the volume overlay"
    },
    {
      "id": "soundDisplay",
      "label": "Sound & Display",
      "section": "System",
      "icon": "audio-volume-high",
      "description": "Volume, audio devices, monitors, brightness and night light"
    },
    {
      "id": "devices",
      "label": "Network & Devices",
      "section": "System",
      "icon": "network-wireless",
      "description": "Wi-Fi, Bluetooth, VPN, Hue lights, keyboard and scrolling"
    },
    {
      "id": "lockPower",
      "label": "Lock & Power",
      "section": "System",
      "icon": "system-lock-screen",
      "description": "Lock screen, idle timeouts and the power menu"
    },
    {
      "id": "advanced",
      "label": "Advanced",
      "section": "System",
      "icon": "preferences-system",
      "description": "Region and units, keybinds, system stats, updates, hooks and plugins"
    },
    {
      "id": "about",
      "label": "About",
      "section": "System",
      "icon": "help-about",
      "description": "Version, build and links"
    }
  ]

  // Ids openTab takes for what is now a subtab, so keybinds and scripts keep working.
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
    "hooks": ["advanced", "hooks/general"],
    "plugins": ["advanced", "plugins/installed"]
  })

  // NPanelWindow's IPC target and Popups.openTab both forward here.
  function openTab(tab) {
    const target = tabAliases[tab] || [tab, ""];
    goTo(target[0], target[1]);
    visible = true;
  }

  Item {
    id: card
    anchors.centerIn: parent
    width: 1040
    height: 800

    Chamfer {
      anchors.fill: parent
      chamferSize: Tokens.chamferPanel
      cutTopRight: true
      cutBottomLeft: true
      fillColor: Colors.alpha(Colors.surface, Tokens.panelOpacity)
      strokeColor: Colors.outline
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
        Layout.preferredWidth: 200
        Layout.minimumWidth: 200
        Layout.maximumWidth: 200
        Layout.fillHeight: true

        tabs: root.tabs
        searchResults: root.searchResults
        searchQuery: root.searchQuery
        activeTab: root.activeTab
        onSearchQueryEdited: text => root.searchQuery = text
        onTabSelected: id => {
          root.jumpSubTab = "";
          root.activeTab = id;
        }
        onJumpToSearchHit: entry => root.jumpToSearchHit(entry)
      }

      // ---------------- Content ----------------
      SettingsContent {
        Layout.fillWidth: true
        Layout.fillHeight: true

        tabs: root.tabs
        activeTab: root.activeTab
        jumpSubTab: root.jumpSubTab
        onNavigate: (tab, subTab) => root.jumpToSearchHit({
                                                         "tab": tab,
                                                         "subTab": subTab
                                                       })
        onCloseRequested: root.visible = false
        targetScreen: root.targetScreen
        screenName: root.screenName
      }
    }
  }
}
