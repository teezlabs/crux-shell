import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Modules.ControlCenter
import qs.Modules.SettingsPanel.Controls
import qs.Widgets

// Every tab binds eagerly and is shown by visible, so a warning-free boot covers all of them.
ColumnLayout {
  id: panel

  // Supplied by SettingsWindow.
  property var tabs: []
  property string activeTab: ""
  property string jumpSubTab: ""
  property var targetScreen: null
  property string screenName: ""

  readonly property var activeTabInfo: panel.tabs.find(t => t.id === panel.activeTab) || {}

  signal navigate(string tab, string subTab)
  signal closeRequested

  // [tab, opening sub-tab] pairs, held by reference: layer effects join tabContentArea.children and shift indexes.
  property var _firstSubTabs: []
  Component.onCompleted: {
    const first = [];
    for (let i = 0; i < tabContentArea.children.length; i++) {
      const tab = tabContentArea.children[i];
      if (tab.subTab !== undefined)
        first.push([tab, tab.subTab]);
    }
    panel._firstSubTabs = first;
  }
  // Sidebar index of the page on screen, so the next one can slide in from the side it sits on.
  property int _pageIndex: -1
  onActiveTabChanged: {
    const next = panel.tabs.findIndex(t => t.id === panel.activeTab);
    if (panel._pageIndex >= 0 && next !== panel._pageIndex) {
      pageSlideFrom.from = next > panel._pageIndex ? Tokens.spaceXl : -Tokens.spaceXl;
      pageIn.restart();
    }
    panel._pageIndex = next;
    if (panel.jumpSubTab !== "")
      return;
    for (const [tab, first] of panel._firstSubTabs)
      tab.subTab = first;
  }

  Layout.margins: 16
  spacing: 12

  ColumnLayout {
    Layout.fillWidth: true
    spacing: 8

    RowLayout {
      Layout.fillWidth: true
      spacing: Tokens.spaceLg

      // Icon tile: the tab's sidebar icon at heading size.
      Item {
        Layout.preferredWidth: 44
        Layout.preferredHeight: 44
        Layout.alignment: Qt.AlignTop

        Chamfer {
          anchors.fill: parent
          chamferSize: Tokens.chamferModule
          cutTopRight: true
          cutBottomLeft: true
          fillColor: Colors.alpha(Colors.primary, 0.14)
          strokeColor: Colors.alpha(Colors.primary, 0.45)
          strokeWidth: Tokens.borderModule
        }

        NIcon {
          anchors.centerIn: parent
          width: 22
          height: 22
          iconName: panel.activeTabInfo.icon || ""
          color: Colors.primary
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        spacing: Tokens.spaceXs

        NText {
          text: panel.activeTabInfo.label || ""
          color: Colors.surfaceText
          size: NText.Size.Title
          Layout.fillWidth: true
        }

        NText {
          visible: text !== ""
          text: panel.activeTabInfo.description || ""
          color: Colors.labelText
          size: NText.Size.BodySm
          Layout.fillWidth: true
        }
      }

      // Chamfered close tile with a drawn X.
      Item {
        id: closeBtn
        width: 26
        height: 26
        Layout.alignment: Qt.AlignTop

        Chamfer {
          anchors.fill: parent
          chamferSize: Tokens.chamferIcon
          cutTopRight: true
          cutBottomLeft: true
          fillColor: closeHover.hovered ? Colors.alpha(Colors.error, 0.16) : "transparent"
          strokeColor: Colors.alpha(Colors.error, closeHover.hovered ? 0.7 : Tokens.destructiveBorderAlpha)
          strokeWidth: Tokens.borderModule
        }

        Canvas {
          id: closeGlyph
          anchors.centerIn: parent
          width: 10
          height: 10
          readonly property color strokeColor: closeHover.hovered ? Colors.error : Colors.surfaceTextMuted
          onStrokeColorChanged: requestPaint()
          onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            ctx.strokeStyle = strokeColor;
            ctx.lineWidth = 1.6;
            ctx.lineCap = "round";
            ctx.beginPath();
            ctx.moveTo(0, 0);
            ctx.lineTo(width, height);
            ctx.moveTo(width, 0);
            ctx.lineTo(0, height);
            ctx.stroke();
          }
        }

        HoverHandler {
          id: closeHover
          cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
          onTapped: panel.closeRequested()
        }
      }
    }

    Rectangle {
      Layout.fillWidth: true
      Layout.preferredHeight: Tokens.borderDivider
      color: Colors.surfaceContainerHigh
    }
  }

  Item {
    id: tabContentArea
    Layout.fillWidth: true
    Layout.fillHeight: true
    // Defensive: clips tabs taller than the card.
    clip: true
    transform: Translate {
      id: pageShift
    }

    ParallelAnimation {
      id: pageIn
      NumberAnimation {
        target: tabContentArea
        property: "opacity"
        from: 0
        to: 1
        duration: Tokens.durationSidebarSlide
        easing.type: Tokens.easingSidebarSlide
      }
      NumberAnimation {
        id: pageSlideFrom
        target: pageShift
        property: "y"
        to: 0
        duration: Tokens.durationSidebarSlide
        easing.type: Tokens.easingSidebarSlide
      }
    }

    HomeTab {
      anchors.fill: parent
      visible: panel.activeTab === "home"
      onNavigate: (tab, subTab) => panel.navigate(tab, subTab)
    }

    GeneralTab {
      anchors.fill: parent
      visible: panel.activeTab === "general"
      initialSubTab: panel.activeTab === "general" ? panel.jumpSubTab : ""
    }

    BarTab {
      anchors.fill: parent
      visible: panel.activeTab === "bar"
      screenName: panel.screenName
      initialSubTab: panel.activeTab === "bar" ? panel.jumpSubTab : ""
    }

    AppearanceTab {
      anchors.fill: parent
      visible: panel.activeTab === "appearance"
      initialSubTab: panel.activeTab === "appearance" ? panel.jumpSubTab : ""
    }

    AudioTab {
      anchors.fill: parent
      visible: panel.activeTab === "audio"
      initialSubTab: panel.activeTab === "audio" ? panel.jumpSubTab : ""
    }

    DisplayTab {
      anchors.fill: parent
      visible: panel.activeTab === "display"
      initialSubTab: panel.activeTab === "display" ? panel.jumpSubTab : ""
    }

    SystemMonitorTab {
      anchors.fill: parent
      visible: panel.activeTab === "systemMonitor"
    }
    UpdatesTab {
      anchors.fill: parent
      visible: panel.activeTab === "updates"
    }

    WallpaperTab {
      anchors.fill: parent
      visible: panel.activeTab === "wallpaper"
      initialSubTab: panel.activeTab === "wallpaper" ? panel.jumpSubTab : ""
    }

    ControlCenterTab {
      anchors.fill: parent
      visible: panel.activeTab === "controlCenter"
      initialSubTab: panel.activeTab === "controlCenter" ? panel.jumpSubTab : ""
    }

    LauncherTab {
      anchors.fill: parent
      visible: panel.activeTab === "launcher"
    }

    DesktopWidgetsTab {
      anchors.fill: parent
      visible: panel.activeTab === "desktopWidgets"
      initialSubTab: panel.activeTab === "desktopWidgets" ? panel.jumpSubTab : ""
    }

    LockScreenTab {
      anchors.fill: parent
      visible: panel.activeTab === "lockScreen"
      initialSubTab: panel.activeTab === "lockScreen" ? panel.jumpSubTab : ""
    }

    IdleTab {
      anchors.fill: parent
      visible: panel.activeTab === "idle"
      initialSubTab: panel.activeTab === "idle" ? panel.jumpSubTab : ""
    }

    NotificationsTab {
      anchors.fill: parent
      visible: panel.activeTab === "notifications"
      initialSubTab: panel.activeTab === "notifications" ? panel.jumpSubTab : ""
    }

    OsdTab {
      anchors.fill: parent
      visible: panel.activeTab === "osd"
    }

    SessionMenuTab {
      anchors.fill: parent
      visible: panel.activeTab === "sessionMenu"
    }

    PeripheralsTab {
      anchors.fill: parent
      visible: panel.activeTab === "peripherals"
    }

    ConnectionsTab {
      anchors.fill: parent
      visible: panel.activeTab === "connections"
      initialSubTab: panel.activeTab === "connections" ? panel.jumpSubTab : ""
    }

    HooksTab {
      anchors.fill: parent
      visible: panel.activeTab === "hooks"
      targetScreen: panel.targetScreen
      initialSubTab: panel.activeTab === "hooks" ? panel.jumpSubTab : ""
    }

    PluginsTab {
      anchors.fill: parent
      visible: panel.activeTab === "plugins"
      initialSubTab: panel.activeTab === "plugins" ? panel.jumpSubTab : ""
    }

    AboutTab {
      anchors.fill: parent
      visible: panel.activeTab === "about"
    }
  }
}
