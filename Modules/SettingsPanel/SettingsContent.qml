import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Services
import qs.Widgets

// Every page binds eagerly and is shown by visible, so a warning-free boot covers all of them.
ColumnLayout {
  id: panel

  // Supplied by SettingsWindow.
  property var tabs: []
  property string activeTab: ""
  property string activePage: ""
  property var targetScreen: null
  property string screenName: ""
  // Whether the window is showing; plugin pages only sample while it is.
  property bool open: false

  readonly property string path: panel.activePage === "" ? panel.activeTab : panel.activeTab + "/" + panel.activePage
  // Every page in sidebar order, as {path, title}.
  readonly property var flatPages: {
    const out = [];
    for (const t of panel.tabs) {
      if (t.pages.length === 0)
        out.push({
          "path": t.id,
          "title": t.label
        });
      for (const p of t.pages)
        out.push({
          "path": t.id + "/" + p.id,
          "title": p.title || p.label
        });
    }
    return out;
  }

  signal navigate(string tab, string page)
  signal closeRequested
  signal openWhatsNew
  signal openSetup

  // Sidebar index of the page on screen, so the next one can slide in from the side it sits on.
  property int _pageIndex: -1
  onPathChanged: {
    const next = panel.flatPages.findIndex(p => p.path === panel.path);
    if (panel._pageIndex >= 0 && next !== panel._pageIndex) {
      pageSlideFrom.from = next > panel._pageIndex ? Tokens.spaceXl : -Tokens.spaceXl;
      pageIn.restart();
    }
    panel._pageIndex = next;
  }

  Layout.margins: 32
  Layout.topMargin: 24
  spacing: 24

  RowLayout {
    Layout.fillWidth: true

    NText {
      text: (panel.flatPages.find(p => p.path === panel.path) || {}).title || ""
      size: NText.Size.Title
      font.pixelSize: Math.round(Tokens.titleSize * 0.75)
      Layout.fillWidth: true
    }

    NSymbol {
      name: "close"
      color: closeHover.hovered ? Colors.error : Colors.surfaceTextMuted

      HoverHandler {
        id: closeHover
        margin: Tokens.spaceMd
        cursorShape: Qt.PointingHandCursor
      }
      TapHandler {
        margin: Tokens.spaceMd
        onTapped: panel.closeRequested()
      }
    }
  }

  Item {
    id: pageArea
    Layout.fillWidth: true
    Layout.fillHeight: true
    // Defensive: clips pages taller than the card.
    clip: true
    transform: Translate {
      id: pageShift
    }

    ParallelAnimation {
      id: pageIn
      NumberAnimation {
        target: pageArea
        property: "opacity"
        from: 0
        to: 1
        duration: Tokens.durationSlide
        easing.type: Tokens.easingSlide
      }
      NumberAnimation {
        id: pageSlideFrom
        target: pageShift
        property: "y"
        to: 0
        duration: Tokens.durationSlide
        easing.type: Tokens.easingSlide
      }
    }

    HomeTab {
      anchors.fill: parent
      visible: panel.path === "home"
      onNavigate: (tab, page) => panel.navigate(tab, page)
      onOpenWhatsNew: panel.openWhatsNew()
    }

    WallpaperLibrarySubTab {
      anchors.fill: parent
      visible: panel.path === "look/library"
    }

    WallpaperThemeSubTab {
      anchors.fill: parent
      visible: panel.path === "look/theme"
    }

    AppearanceColorsSubTab {
      anchors.fill: parent
      visible: panel.path === "look/presets"
    }

    AppearanceGeneralSubTab {
      anchors.fill: parent
      visible: panel.path === "look/interface"
    }

    LooksSubTab {
      anchors.fill: parent
      visible: panel.path === "look/saved"
    }

    BarLayoutSubTab {
      anchors.fill: parent
      visible: panel.path === "bar/layout"
    }

    BarAppearanceSubTab {
      anchors.fill: parent
      visible: panel.path === "bar/appearance"
    }

    BarWidgetsSubTab {
      anchors.fill: parent
      visible: panel.path === "bar/widgets"
      screenName: panel.screenName
      onNavigate: (tab, page) => panel.navigate(tab, page)
    }

    BarMonitorsSubTab {
      anchors.fill: parent
      visible: panel.path === "bar/monitors"
    }

    DesktopWidgetsGeneralSubTab {
      anchors.fill: parent
      visible: panel.path === "desktopWidgets/general"
    }

    DesktopWidgetsClockSubTab {
      anchors.fill: parent
      visible: panel.path === "desktopWidgets/clock"
    }

    DesktopWidgetsMusicSubTab {
      anchors.fill: parent
      visible: panel.path === "desktopWidgets/music"
    }

    DesktopWidgetsWeatherSubTab {
      anchors.fill: parent
      visible: panel.path === "desktopWidgets/weather"
    }

    ControlCenterButtonsSubTab {
      anchors.fill: parent
      visible: panel.path === "controlCenter/buttons"
    }

    ControlCenterCardsSubTab {
      anchors.fill: parent
      visible: panel.path === "controlCenter/cards"
      onNavigate: (tab, page) => panel.navigate(tab, page)
    }

    LauncherTab {
      anchors.fill: parent
      visible: panel.path === "launcher"
    }

    NotificationsGeneralSubTab {
      anchors.fill: parent
      visible: panel.path === "notifications/general"
    }

    NotificationsDurationSubTab {
      anchors.fill: parent
      visible: panel.path === "notifications/duration"
    }

    NotificationsHistorySubTab {
      anchors.fill: parent
      visible: panel.path === "notifications/history"
    }

    OsdTab {
      anchors.fill: parent
      visible: panel.path === "notifications/osd"
    }

    AudioVolumeSubTab {
      anchors.fill: parent
      visible: panel.path === "soundDisplay/volume"
    }

    AudioDevicesSubTab {
      anchors.fill: parent
      visible: panel.path === "soundDisplay/devices"
    }

    AudioMediaSubTab {
      anchors.fill: parent
      visible: panel.path === "soundDisplay/media"
    }

    DisplayBrightnessSubTab {
      anchors.fill: parent
      visible: panel.path === "soundDisplay/brightness"
    }

    DisplayNightLightSubTab {
      anchors.fill: parent
      visible: panel.path === "soundDisplay/nightLight"
    }

    ConnectionsWifiSubTab {
      anchors.fill: parent
      visible: panel.path === "devices/wifi"
    }

    ConnectionsBluetoothSubTab {
      anchors.fill: parent
      visible: panel.path === "devices/bluetooth"
    }

    DevicesVpnSubTab {
      anchors.fill: parent
      visible: panel.path === "devices/vpn"
    }

    DevicesKeyboardSubTab {
      anchors.fill: parent
      visible: panel.path === "devices/keyboard"
    }

    LockScreenAppearanceSubTab {
      anchors.fill: parent
      visible: panel.path === "lockPower/lockScreen"
    }

    LockScreenBehaviorSubTab {
      anchors.fill: parent
      visible: panel.path === "lockPower/unlocking"
    }

    LockScreenMonitorsSubTab {
      anchors.fill: parent
      visible: panel.path === "lockPower/lockMonitors"
    }

    IdleBehaviorSubTab {
      anchors.fill: parent
      visible: panel.path === "lockPower/idle"
    }

    IdleCustomSubTab {
      anchors.fill: parent
      visible: panel.path === "lockPower/idleCommands"
    }

    SessionMenuTab {
      anchors.fill: parent
      visible: panel.path === "lockPower/powerMenu"
    }

    AdvancedRegionSubTab {
      anchors.fill: parent
      visible: panel.path === "advanced/region"
    }

    GeneralKeybindsSubTab {
      anchors.fill: parent
      visible: panel.path === "advanced/keybinds"
    }

    SystemMonitorTab {
      anchors.fill: parent
      visible: panel.path === "advanced/stats"
    }

    UpdatesTab {
      anchors.fill: parent
      visible: panel.path === "advanced/updates"
    }

    HooksGeneralSubTab {
      anchors.fill: parent
      visible: panel.path === "advanced/hooks"
    }

    HooksListSubTab {
      anchors.fill: parent
      visible: panel.path === "advanced/hookCommands"
      targetScreen: panel.targetScreen
    }

    PluginsInstalledSubTab {
      anchors.fill: parent
      visible: panel.path === "plugins/installed"
      onNavigate: (tab, page) => panel.navigate(tab, page)
    }

    PluginsAvailableSubTab {
      anchors.fill: parent
      visible: panel.path === "plugins/available"
    }

    PluginsSourcesSubTab {
      anchors.fill: parent
      visible: panel.path === "plugins/sources"
    }

    UsersTab {
      anchors.fill: parent
      visible: panel.path === "users"
    }

    // Plugins' own pages. Loaded only while open, so a plugin's code never runs unasked.
    Repeater {
      model: ScriptModel {
        values: Plugins.idsFor("settings")
      }

      delegate: Loader {
        required property string modelData
        anchors.fill: parent
        active: panel.path === "plugins/plugin:" + modelData
        visible: active
        source: Plugins.path(modelData, "settings")
        onLoaded: if (item.active !== undefined)
          item.active = Qt.binding(() => panel.open)
      }
    }

    AboutTab {
      anchors.fill: parent
      visible: panel.path === "about"
      onOpenWhatsNew: panel.openWhatsNew()
      onOpenSetup: panel.openSetup()
    }
  }
}
