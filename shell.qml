//@ pragma UseQApplication
//@ pragma Env QSG_RENDER_LOOP=basic
// crux shell entry point (`qs -c crux`). UseQApplication is required for the tray's DBusMenu popups.

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.Commons
import qs.Modules.Background
import qs.Modules.Bar
import qs.Modules.ControlCenter
import qs.Modules.Notifications
import qs.Modules.Popups
import qs.Modules.Wallpaper
import qs.Modules.LockScreen
import qs.Modules.OSD
import qs.Modules.Polkit
import qs.Modules.Tooltip
import qs.Modules.SetupWizard
import qs.Modules.WhatsNew
// Imported, not instantiated: a module reached only from a Loader-loaded bar widget needs one static import to register.
import qs.Modules.Launcher
import qs.Modules.Popups.Contents
import qs.Modules.SessionMenu
import qs.Modules.SettingsPanel
import qs.Modules.SettingsPanel.Controls
import qs.Widgets
import qs.Services

ShellRoot {
  Component.onCompleted: HyprRules.apply()

  PolkitAgent {}

  Background {}

  DesktopWidgets {}

  ToastOverlay {}

  LockScreen {}

  // Wallpaper browser, one per screen; "wallpaperBrowser" routes to the focused monitor's instance.
  WallpaperSelectorWindow {}

  // Flat, screen-agnostic IPC target — wallpaper.path/theme aren't per-screen concepts.
  IpcHandler {
    target: "wallpaper"
    function set(path: string): void {
      Settings.data.wallpaper.path = path;
      if (Settings.data.wallpaper.autoTheme)
        Matugen.generateFrom(path);
    }
    function retheme(scheme: string, colorIndex: int): void {
      Settings.data.wallpaper.matugenScheme = scheme;
      Settings.data.wallpaper.matugenColorIndex = colorIndex;
      if (Settings.data.wallpaper.path !== "")
        Matugen.generateFrom(Settings.data.wallpaper.path);
    }
  }

  // Boot init for singletons that must not run at import time.
  Timer {
    id: bootTimer
    interval: 0
    running: true
    repeat: false
    onTriggered: {
      Hooks.init();
      Idle.init();
      NightLightService.init();
      WindowCorners.init();
      ClipboardService.init();
      Looks.init();
      // Off leaves the user's own Hyprland config alone.
      if (Settings.data.general.reverseScroll)
        applyReverseScroll();
    }
  }

  // Set at runtime, so it's applied on every boot and live on toggle.
  Process {
    id: reverseScrollProc
  }
  function applyReverseScroll() {
    reverseScrollProc.command = ["hyprctl", "eval", "hl.config({ input = { natural_scroll = " + Settings.data.general.reverseScroll + " } })"];
    reverseScrollProc.running = true;
  }
  Connections {
    target: Settings.data.general
    function onReverseScrollChanged() {
      applyReverseScroll();
    }
  }

  Timer {
    id: wallpaperCycleTimer
    interval: Settings.data.wallpaper.autoCycleMinutes * 60 * 1000
    running: Settings.isLoaded && Settings.data.wallpaper.autoCycle
    repeat: true
    onTriggered: wallpaperCycleScan.running = true
  }

  Process {
    id: wallpaperCycleScan
    command: ["find", Settings.data.wallpaper.directory, "-maxdepth", "1", "-type", "f", "(", "-iname", "*.jpg", "-o", "-iname", "*.jpeg", "-o", "-iname", "*.png", "-o", "-iname", "*.webp", ")"]
    stdout: StdioCollector {
      id: wallpaperCycleCollector
      waitForEnd: true
    }
    onExited: exitCode => {
      var files = wallpaperCycleCollector.text.split("\n").filter(l => l.length > 0);
      if (files.length === 0)
        return;
      files.sort();
      var next;
      if (Settings.data.wallpaper.autoCycleMode === "sequential") {
        var idx = files.indexOf(Settings.data.wallpaper.path);
        next = files[(idx + 1) % files.length];
      } else {
        // Random, but never the same wallpaper twice in a row when there's a choice.
        do {
          next = files[Math.floor(Math.random() * files.length)];
        } while (files.length > 1 && next === Settings.data.wallpaper.path);
      }
      Settings.data.wallpaper.path = next;
      if (Settings.data.wallpaper.autoTheme)
        Matugen.generateFrom(next);
    }
  }

  // Volume IPC for the media keys (keybinds.lua) and anything else nudging the default sink.
  IpcHandler {
    target: "volume"
    function increase(): void {
      var sink = Pipewire.ready ? Pipewire.defaultAudioSink : null;
      if (!sink || !sink.audio)
        return;
      sink.audio.muted = false;
      sink.audio.volume = Math.min(Settings.data.audio.volumeOverdrive ? 1.5 : 1, sink.audio.volume + Settings.data.audio.step);
    }
    function decrease(): void {
      var sink = Pipewire.ready ? Pipewire.defaultAudioSink : null;
      if (!sink || !sink.audio)
        return;
      sink.audio.volume = Math.max(0, sink.audio.volume - Settings.data.audio.step);
    }
    function muteOutput(): void {
      var sink = Pipewire.ready ? Pipewire.defaultAudioSink : null;
      if (!sink || !sink.audio)
        return;
      sink.audio.muted = !sink.audio.muted;
    }
  }

  // Screen-agnostic popup IPC targets, once for the whole shell.
  PopupAliases {}

  // Night light from a keybind, through the same service as the bar widget and Control Center.
  IpcHandler {
    target: "nightLight"
    function status(): string {
      return NightLightService.forced ? "forced" : (NightLightService.enabled ? "on" : "off");
    }
    function cycle(): string {
      NightLightService.cycle();
      return status();
    }
    function on(): string {
      NightLightService.setEnabled(true);
      return status();
    }
    function off(): string {
      NightLightService.setEnabled(false);
      return status();
    }
  }

  // Keep-awake from a keybind, sharing the bar widget's and Control Center's state.
  IpcHandler {
    target: "keepAwake"
    function status(): string {
      return IdleInhibitorService.active ? "on" : "off";
    }
    function toggle(): string {
      IdleInhibitorService.toggle();
      return IdleInhibitorService.active ? "on" : "off";
    }
    function on(): string {
      IdleInhibitorService.setActive(true);
      return "on";
    }
    function off(): string {
      IdleInhibitorService.setActive(false);
      return "off";
    }
  }

  // Game mode from a keybind; it applies asynchronously, so toggle() reports the state it was asked for.
  IpcHandler {
    target: "gameMode"
    function status(): string {
      return GameMode.active ? "on" : "off";
    }
    function toggle(): string {
      const next = !GameMode.active;
      GameMode.toggle();
      return next ? "on" : "off";
    }
    function on(): string {
      GameMode.enable();
      return "on";
    }
    function off(): string {
      GameMode.disable();
      return "off";
    }
  }

  // Power profile from a keybind, without going through the bar icon.
  IpcHandler {
    target: "powerProfile"
    function current(): string {
      return PowerProfileService.available ? PowerProfileService.key() : "unavailable";
    }
    function cycle(): string {
      PowerProfileService.cycle();
      return PowerProfileService.key();
    }
    function set(name: string): string {
      PowerProfileService.setProfile(PowerProfileService.fromKey(name));
      return PowerProfileService.key();
    }
  }

  // Theming from a keybind or script, without going through the panel.
  IpcHandler {
    target: "darkMode"
    function status(): string {
      return Matugen.darkMode ? "dark" : "light";
    }
    function toggle(): string {
      Matugen.toggleDarkMode();
      return status();
    }
    function set(mode: string): string {
      Matugen.setDarkMode(mode !== "light");
      return status();
    }
  }

  IpcHandler {
    target: "theme"
    function schemes(): string {
      return ColorSchemes.schemes.map(s => s.name).join("\n");
    }
    function scheme(name: string): string {
      ColorSchemes.apply(name);
      return name;
    }
    function current(): string {
      return Settings.data.theme.colorScheme || "(wallpaper colors)";
    }
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: root
      required property var modelData
      screen: modelData

      readonly property string wantedPosition: Settings.isLoaded ? Settings.getBarPositionForScreen(screen.name) : "top"
      // The edge in use. On a move the bar slides into its edge, unmaps, and slides out of the new one. Changing a mapped
      // bar's edge makes Hyprland stretch the window between the two shapes (docs/design-notes.md).
      property string barPosition: "top"
      property bool moving: false
      // 1 is pushed all the way into the edge.
      property real slide: 1

      function place(): void {
        root.moving = true;
        root.slide = 1;
        root.barPosition = root.wantedPosition;
        Qt.callLater(() => root.moving = false);
      }
      onWantedPositionChanged: {
        slideIn.stop();
        if (root.backingWindowVisible)
          slideOut.restart();
        else
          root.place();
      }
      onBackingWindowVisibleChanged: if (root.backingWindowVisible)
        slideIn.restart()
      Component.onCompleted: root.place()

      NumberAnimation {
        id: slideOut
        target: root
        property: "slide"
        to: 1
        duration: Tokens.durationBarSlide
        easing.type: Tokens.easingBarSlideOut
        onFinished: root.place()
      }
      NumberAnimation {
        id: slideIn
        target: root
        property: "slide"
        to: 0
        duration: Tokens.durationBarSlide
        easing.type: Tokens.easingBarSlideIn
      }
      readonly property bool barIsVertical: barPosition === "left" || barPosition === "right"
      readonly property bool screenIsPortrait: screen.height > screen.width
      // docs/design-notes.md, "Portrait-monitor bar"; only widgets confirmed safe use it.
      readonly property bool contentVertical: barIsVertical || screenIsPortrait
      readonly property int effectiveThickness: Settings.data.bar.thickness
      readonly property bool autoHide: Settings.data.bar.autoHide
      readonly property bool shownOnThisScreen: Settings.data.bar.monitors.length === 0 || Settings.data.bar.monitors.includes(screen.name)
      property bool hovered: false
      // Stays mapped while auto-hidden so hover detection keeps working.
      readonly property bool barShown: !autoHide || hovered

      anchors {
        top: barPosition === "top" || barIsVertical
        bottom: barPosition === "bottom" || barIsVertical
        left: barPosition === "left" || !barIsVertical
        right: barPosition === "right" || !barIsVertical
      }
      // A wider border grows outward: the window takes it out of the margin, and past the bar's inner side.
      readonly property int effectiveFloatMargin: Tokens.barWindowMargin
      readonly property int edgeGrow: Tokens.barMargin - Tokens.barWindowMargin
      margins {
        top: root.effectiveFloatMargin
        bottom: root.effectiveFloatMargin
        left: root.effectiveFloatMargin
        right: root.effectiveFloatMargin
      }
      // When vertical, top+bottom anchors fill height and only implicitWidth matters (and vice versa).
      readonly property int joinGap: Tokens.barDocked ? Tokens.barJoinGap : 0
      readonly property int stripThickness: root.effectiveThickness + root.joinGap
      implicitWidth: root.stripThickness + root.edgeGrow + Tokens.barBorderGrowPx
      implicitHeight: root.stripThickness + root.edgeGrow + Tokens.barBorderGrowPx
      // Transparent so the margins read as a gap around the floating pill.
      color: "transparent"

      // Unmapped on screens the Monitors list excludes. Waits for Settings (or margins lock in at defaults) and for the backdrop, so it maps first and stacks below.
      visible: root.shownOnThisScreen && Settings.isLoaded && !root.moving && (root.autoHide || backdrop.visible)

      BarBackdrop {
        id: backdrop
        targetScreen: root.screen
        barPosition: root.barPosition
        visible: root.shownOnThisScreen && Settings.isLoaded && !root.moving && !root.autoHide
      }

      WlrLayershell.layer: WlrLayer.Top
      WlrLayershell.namespace: "crux-bar"
      // Auto-hide reserves no space; windows get the strip back while the bar is hidden.
      WlrLayershell.exclusionMode: root.autoHide ? ExclusionMode.Ignore : ExclusionMode.Auto

      HoverHandler {
        onHoveredChanged: root.hovered = hovered
      }

      // Transparent bar with an edge-glow line by default; the strip background is opt-in (docs/design-notes.md).
      Item {
        id: barRect
        anchors.fill: parent
        transform: Translate {
          x: root.barIsVertical ? root.slide * root.width * (root.barPosition === "left" ? -1 : 1) : 0
          y: root.barIsVertical ? 0 : root.slide * root.height * (root.barPosition === "top" ? -1 : 1)
        }
        opacity: root.barShown ? 1 : 0
        Behavior on opacity {
          NumberAnimation {
            duration: Tokens.durationBarFade
          }
        }

        // The strip at its 1px size; borders past 1px draw outside it, clipped where the window meets the screen edge.
        Item {
          readonly property bool leadEdge: root.barPosition === "left" || root.barPosition === "top"
          x: root.barIsVertical ? (leadEdge ? root.edgeGrow : Tokens.barBorderGrowPx) : root.edgeGrow
          y: root.barIsVertical ? root.edgeGrow : (leadEdge ? root.edgeGrow : Tokens.barBorderGrowPx)
          width: root.barIsVertical ? root.stripThickness : parent.width - root.edgeGrow * 2
          height: root.barIsVertical ? parent.height - root.edgeGrow * 2 : root.stripThickness

          Chamfer {
            // Bar-strip background: floating, it cuts opposite corners at its ends; square when docked.
            visible: Settings.data.bar.showBackground
            anchors.fill: parent
            anchors.margins: -Tokens.barBorderGrow
            chamferSize: Settings.data.bar.floating ? Tokens.chamferBarFloating : 0
            chamferExtra: Tokens.barBorderChamferExtra
            fillCutExtra: Tokens.barBorderGrow / 2
            cutTopRight: Settings.data.bar.floating
            cutBottomLeft: Settings.data.bar.floating
            fillColor: Colors.alpha(Colors.surface, Settings.data.bar.barBackgroundOpacity)
          }

          // The border option, following the floating bar's chamfered shape. Docked, only the inner edge below has a line:
          // the other sides are the screen's own edges.
          NPlate {
            // Only around a real strip: without one it boxed in the widget plates, which cut the other corners.
            visible: Settings.data.bar.showBorder && Tokens.barPill
            anchors.fill: parent
            anchors.margins: -Tokens.barBorderGrow
            chamferSize: Tokens.chamferBarFloating
            chamferExtra: Tokens.barBorderChamferExtra
            fillColor: "transparent"
            strokeColor: Colors.barLine
            strokeWidth: Settings.data.bar.borderWidth
          }

          // Inner edge line that SlideCard drawers overlap and join into.
          Rectangle {
            readonly property bool bordered: Settings.data.bar.showBorder
            readonly property real line: bordered ? Settings.data.bar.borderWidth : Tokens.borderPanel
            visible: !Settings.data.bar.floating && bordered
            // Its first pixel is inside the strip; the rest grows away from the bar.
            x: root.barPosition === "left" ? parent.width - 1 : (root.barPosition === "right" ? 1 - width : 0)
            y: root.barPosition === "top" ? parent.height - 1 : (root.barPosition === "bottom" ? 1 - height : 0)
            width: root.barIsVertical ? line : parent.width
            height: root.barIsVertical ? parent.height : line
            color: Colors.barLine
          }

          // Modules keep the configured thickness, centred in the strip that joinGap widens.
          Item {
            x: root.barIsVertical ? root.joinGap / 2 : 0
            y: root.barIsVertical ? 0 : root.joinGap / 2
            width: root.barIsVertical ? root.effectiveThickness : parent.width
            height: root.barIsVertical ? parent.height : root.effectiveThickness

            Bar {
              screen: root.screen
              vertical: root.barIsVertical
              contentVertical: root.contentVertical
            }
          }
        }
      }

      VolumeOsd {
        targetScreen: root.screen
      }

      TooltipOverlay {
        targetScreen: root.screen
      }

      NotificationsWindow {
        targetScreen: root.screen
      }

      WhatsNewWindow {
        targetScreen: root.screen
      }

      SetupWizard {
        targetScreen: root.screen
      }

      // Always-mapped popup overlay, one per screen, independent of which bar widgets are configured.
      PopupHost {
        targetScreen: root.screen
      }
    }
  }
}
