import QtQuick

// Static index for the settings search. Keep it in sync when settings move.
Item {
  id: root

  readonly property var entries: [
    // ---- Fonts, region and input ----
    { "label": "Font family", "description": "Interface font used across the shell", "tab": "look", "subTab": "interface", "keywords": "font typeface" },
    { "label": "UI scale", "description": "Global multiplier for every font-size token", "tab": "look", "subTab": "interface", "keywords": "scale zoom size" },
    { "label": "Keybinds", "description": "Edit ~/.config/hypr/keybinds.lua, then hyprctl reload", "tab": "advanced", "subTab": "keybinds", "keywords": "shortcuts keys hyprland" },
    { "label": "Monospaced font", "description": "Font used by the keybinds viewer and hook command fields", "tab": "look", "subTab": "interface", "keywords": "font mono code" },
    { "label": "Reverse scrolling", "description": "Natural scroll direction, applied live via hyprctl", "tab": "devices", "subTab": "keyboard", "keywords": "natural scroll direction touchpad mouse" },
    { "label": "Bar clock time format", "description": "Qt date/time format for the bar's Clock widget", "tab": "advanced", "subTab": "region", "keywords": "region locale 24 hour 12 hour clock" },
    { "label": "Bar clock date format", "description": "Qt date/time format for the bar's Clock widget", "tab": "advanced", "subTab": "region", "keywords": "region locale date" },

    // ---- Bar > Layout / Appearance / Monitors / Widgets ----
    { "label": "Bar position", "description": "Which screen edge the bar sits on", "tab": "bar", "subTab": "layout", "keywords": "top bottom left right edge" },
    { "label": "Bar thickness", "description": "Cross-axis size of the bar strip", "tab": "bar", "subTab": "layout", "keywords": "size height width" },
    { "label": "Density presets", "description": "Comfortable/Compact bundle for thickness, spacing, and padding", "tab": "bar", "subTab": "layout", "keywords": "comfortable compact size" },
    { "label": "Widget spacing", "description": "Gap between bar widgets", "tab": "bar", "subTab": "layout", "keywords": "gap padding" },
    { "label": "Content padding", "description": "Inset between bar content and its edges", "tab": "bar", "subTab": "layout" },
    { "label": "Floating gap", "description": "Gap between the bar and the screen edge", "tab": "bar", "subTab": "layout", "keywords": "float margin" },
    { "label": "Auto-hide bar", "description": "Hide until the pointer touches the bar's screen edge", "tab": "bar", "subTab": "appearance", "keywords": "autohide hide" },
    { "label": "Bar border", "description": "Show/hide and width of the bar's border", "tab": "bar", "subTab": "appearance", "keywords": "outline stroke" },
    { "label": "Bar background opacity", "description": "Opacity of the bar strip and the drawers joined to it", "tab": "bar", "subTab": "appearance", "keywords": "transparency alpha strip" },
    { "label": "Bar module opacity", "description": "Opacity of the module plates and group surfaces", "tab": "bar", "subTab": "appearance", "keywords": "transparency alpha plates" },
    { "label": "Per-monitor bar overrides", "description": "Position and widgets per screen", "tab": "bar", "subTab": "monitors", "keywords": "monitor screens dp-1 dp-2 override" },
    { "label": "Bar monitors", "description": "Which screens show the bar", "tab": "bar", "subTab": "monitors", "keywords": "screens displays dp-1 dp-2 hide show" },
    { "label": "Bar widgets", "description": "Add, remove and drag-reorder widgets on the bar", "tab": "bar", "subTab": "widgets", "keywords": "add remove reorder drag" },
    { "label": "Widget settings", "description": "Options for custom buttons, spacers, the tray and other widgets", "tab": "bar", "subTab": "widgets", "keywords": "edit custom button spacer" },

    // ---- Appearance > General / Colors ----
    { "label": "Window corners", "description": "Which corners Hyprland chamfers on every window", "tab": "look", "subTab": "interface", "keywords": "chamfer rounding border hyprland cut" },
    { "label": "Avatar image", "description": "Picture in the Control Center header", "tab": "look", "subTab": "interface", "keywords": "profile picture user" },
    { "label": "Home", "description": "crux overview: theme, quick settings and shortcuts", "tab": "home", "subTab": "", "keywords": "overview start dashboard github" },
    { "label": "Restart crux", "description": "Reload every widget and settings page", "tab": "home", "subTab": "", "keywords": "reload relaunch" },
    { "label": "Color presets", "description": "Built-in palette presets for the theme", "tab": "look", "subTab": "presets", "keywords": "palette scheme" },
    { "label": "Manual colors", "description": "Hand-pick individual theme role colors", "tab": "look", "subTab": "presets", "keywords": "palette hex" },
    { "label": "Dark mode", "description": "Switch between the cached dark and light theme branches", "tab": "look", "subTab": "presets", "keywords": "light theme" },

    // ---- Audio ----
    { "label": "Volume scroll step", "description": "Volume change per scroll notch / hardware key", "tab": "soundDisplay", "subTab": "volume", "keywords": "step increment" },
    { "label": "Output devices", "description": "Available audio outputs (shown in the sound popup)", "tab": "soundDisplay", "subTab": "devices", "keywords": "sink speaker" },
    { "label": "Input devices", "description": "Available audio inputs", "tab": "soundDisplay", "subTab": "devices", "keywords": "microphone source" },
    { "label": "Preferred media player", "description": "Which MPRIS player the bar media widget shows when more than one is active", "tab": "soundDisplay", "subTab": "media", "keywords": "mpris spotify firefox music" },

    // ---- Display > Brightness / Night Light ----
    { "label": "Brightness", "description": "Internal backlight control via brightnessctl", "tab": "soundDisplay", "subTab": "brightness", "keywords": "backlight screen" },
    { "label": "Brightness scroll step", "description": "% change per scroll notch", "tab": "soundDisplay", "subTab": "brightness" },
    { "label": "Enforce minimum brightness", "description": "Never let brightness drop to an unrecoverable 0%", "tab": "soundDisplay", "subTab": "brightness", "keywords": "min guard" },
    { "label": "Night light", "description": "Blue-light filter backed by wlsunset", "tab": "soundDisplay", "subTab": "nightLight", "keywords": "blue light filter gamma" },
    { "label": "Force night light now", "description": "Bypass the schedule and apply night temperature immediately", "tab": "soundDisplay", "subTab": "nightLight", "keywords": "force override" },
    { "label": "Night/day temperature", "description": "Kelvin for the night and day color temperatures", "tab": "soundDisplay", "subTab": "nightLight", "keywords": "kelvin temp" },
    { "label": "Night light schedule", "description": "Manual sunrise and sunset times", "tab": "soundDisplay", "subTab": "nightLight", "keywords": "sunrise sunset schedule" },
    { "label": "Use my location", "description": "Real sunrise/sunset for night light via IP geolocation", "tab": "soundDisplay", "subTab": "nightLight", "keywords": "location geolocation auto automatic" },

    // ---- Hue ----
    { "label": "Hue bridge", "description": "Philips Hue bridge IP and authentication", "tab": "devices", "subTab": "hue", "keywords": "philips lights" },
    { "label": "Hue rooms & zones", "description": "Pick which Hue group the bar widget controls", "tab": "devices", "subTab": "hue", "keywords": "group light" },

    // ---- System Monitor ----
    { "label": "System monitor sampling", "description": "How often system stats refresh", "tab": "advanced", "subTab": "stats", "keywords": "refresh interval cpu ram" },
    { "label": "System monitor warn threshold", "description": "% at which CPU/RAM reads as warning-colored", "tab": "advanced", "subTab": "stats", "keywords": "warning" },
    { "label": "Battery thresholds", "description": "Low and critical percent for battery color states", "tab": "advanced", "subTab": "stats", "keywords": "low critical" },
    { "label": "Power profile", "description": "PowerSaver/Balanced/Performance switcher in the battery popup", "tab": "advanced", "subTab": "stats", "keywords": "powerprofilesctl performance" },

    // ---- Updates ----
    { "label": "Update check interval", "description": "How often the pending package count is refreshed", "tab": "advanced", "subTab": "updates", "keywords": "pacman yay checkupdates aur refresh" },
    { "label": "Hide updates widget at zero", "description": "Drop the bar widget while nothing is pending", "tab": "advanced", "subTab": "updates", "keywords": "hide empty zero" },
    { "label": "Update commands", "description": "Terminal wrapper and custom count/upgrade command overrides", "tab": "advanced", "subTab": "updates", "keywords": "terminal kitty pacman yay command" },

    // ---- Peripherals ----
    { "label": "Keyboard device", "description": "Physical keyboard selection for layout and lock-key widgets", "tab": "devices", "subTab": "keyboard", "keywords": "device name input" },
    { "label": "Lock key indicators", "description": "Show Caps/Num/Scroll Lock indicators, hide when off", "tab": "devices", "subTab": "keyboard", "keywords": "capslock numlock scrolllock" },
    { "label": "VPN connections", "description": "Configured NetworkManager VPN profiles", "tab": "devices", "subTab": "vpn", "keywords": "vpn wireguard nmcli" },

    // ---- Control Center ----
    { "label": "Show weather card", "description": "Toggle the forecast card in the Control Center popup", "tab": "controlCenter", "subTab": "cards", "keywords": "forecast weather" },
    { "label": "Temperature unit", "description": "Fahrenheit or Celsius for the weather card", "tab": "advanced", "subTab": "region", "keywords": "fahrenheit celsius degrees" },
    { "label": "Control Center cards", "description": "Reorder or hide the cards in the Control Center", "tab": "controlCenter", "subTab": "cards", "keywords": "order hide drag reorder media notifications homelab stats" },
    { "label": "Shortcut buttons", "description": "Choose and order the Control Center's shortcut buttons", "tab": "controlCenter", "subTab": "buttons", "keywords": "control center shortcuts buttons actions record lock clipboard" },
    { "label": "Toggle tiles", "description": "Choose and order the Control Center's toggle tiles", "tab": "controlCenter", "subTab": "buttons", "keywords": "control center quick toggles tiles wifi bluetooth" },
    { "label": "Screenshot command", "description": "Command run by the screenshot shortcut", "tab": "controlCenter", "subTab": "buttons", "keywords": "capture rishot screenshot" },
    { "label": "Homelab hosts", "description": "Hosts the Control Center pings while open", "tab": "controlCenter", "subTab": "cards", "keywords": "server ping status lab homelab proxmox" },
    { "label": "Homelab dashboard", "description": "Link opened from the Control Center's homelab card", "tab": "controlCenter", "subTab": "cards", "keywords": "dashboard url homelab" },

    // ---- Launcher ----
    { "label": "Fuzzy matching", "description": "Fuzzy vs plain substring app search", "tab": "launcher", "subTab": "", "keywords": "launcher apps search fuzzysort" },
    { "label": "Launcher result limit", "description": "Max apps shown in the launcher", "tab": "launcher", "subTab": "", "keywords": "launcher results count" },
    { "label": "Run-command prefix", "description": "Prefix that runs the rest of the query as a shell command", "tab": "launcher", "subTab": "", "keywords": "launcher exec shell command run" },
    { "label": "SSH from the launcher", "description": "Prefix that lists SSH hosts, and the terminal they open in", "tab": "launcher", "subTab": "", "keywords": "ssh hosts terminal kitty remote server" },
    { "label": "Web search from the launcher", "description": "Prefix that searches the web, and the search engine URL", "tab": "launcher", "subTab": "", "keywords": "web search google duckduckgo browser url engine" },
    { "label": "Clipboard history size", "description": "How many cliphist entries are shown/kept in the popup", "tab": "launcher", "subTab": "", "keywords": "clipboard cliphist history" },

    // ---- Connections ----
    { "label": "Saved Wi-Fi networks", "description": "Autoconnect priority and removal for saved networks", "tab": "devices", "subTab": "wifi", "keywords": "wifi nmcli priority autoconnect forget" },
    { "label": "Bluetooth discoverable", "description": "Let other devices see this machine while on", "tab": "devices", "subTab": "bluetooth", "keywords": "bluetooth pairing visible" },

    // ---- Wallpaper ----
    { "label": "Wallpaper directory", "description": "Where the wallpaper picker looks for images", "tab": "look", "subTab": "library", "keywords": "folder images" },
    { "label": "Close on select", "description": "Dismiss the wallpaper browser once a wallpaper is applied", "tab": "look", "subTab": "library", "keywords": "browser dismiss auto close picker" },
    { "label": "Auto-theme", "description": "Regenerate theme colors from the wallpaper on pick", "tab": "look", "subTab": "theme", "keywords": "matugen colors" },
    { "label": "Theme generation", "description": "Matugen scheme and source-color index", "tab": "look", "subTab": "theme", "keywords": "matugen scheme color index" },
    { "label": "System templates", "description": "Write theme colors into app configs (kitty, GTK, Qt, yazi, ...)", "tab": "look", "subTab": "theme", "keywords": "kitty gtk qt yazi discord pywalfox btop starship hyprland neovim nvim cava" },
    { "label": "Sync system theme (gsettings)", "description": "Sets color-scheme prefer-dark so GTK4/libadwaita apps render dark", "tab": "look", "subTab": "theme", "keywords": "gnome gtk dark mode adwaita" },
    { "label": "Switch transition", "description": "Which shader plays when the wallpaper changes", "tab": "look", "subTab": "library", "keywords": "fade wipe disc stripes pixelate honeycomb animation" },

    // ---- Desktop Widgets ----
    { "label": "Monitors", "description": "Arrange screens, resolution, refresh rate, scale and rotation", "tab": "soundDisplay", "subTab": "monitors", "keywords": "monitors displays screens resolution refresh hz scale rotation layout arrange position" },
    { "label": "Desktop widgets", "description": "Clock, music and weather cards pinned to the desktop", "tab": "desktopWidgets", "subTab": "general", "keywords": "desktop cards" },
    { "label": "Edit desktop layout", "description": "Move and resize desktop widgets on a grid", "tab": "desktopWidgets", "subTab": "general", "keywords": "desktop widgets edit grid snap resize move layout" },
    { "label": "Desktop clock", "description": "Big clock with a date line on the desktop", "tab": "desktopWidgets", "subTab": "clock", "keywords": "desktop clock time date widget" },
    { "label": "Weather card", "description": "Show/hide and position of the weather card", "tab": "desktopWidgets", "subTab": "weather" },
    { "label": "Media card", "description": "Show/hide and position of the now-playing card", "tab": "desktopWidgets", "subTab": "music", "keywords": "now playing" },

    // ---- OSD ----
    { "label": "Volume OSD", "description": "Volume overlay — enabled, position, duration", "tab": "notifications", "subTab": "osd", "keywords": "overlay popup" },

    // ---- Session Menu ----
    { "label": "Session menu actions", "description": "Which power actions show, their names, your own actions, and which need a confirm tap", "tab": "lockPower", "subTab": "powerMenu", "keywords": "power lock suspend logout reboot shutdown confirm custom command rename" },

    // ---- Plugins ----
    { "label": "Plugins", "description": "Discovered and enabled local plugins", "tab": "advanced", "subTab": "plugins", "keywords": "extensions add" },

    // ---- About ----
    { "label": "About crux", "description": "Version, config paths, restart the shell", "tab": "about", "subTab": "", "keywords": "version info restart reload" },

    // ---- Lock Screen ----
    { "label": "Lock screen clock", "description": "Time and date format on the lock screen", "tab": "lockPower", "subTab": "lockScreen", "keywords": "time format clock" },
    { "label": "Lock screen blur", "description": "How much the background blurs when locked", "tab": "lockPower", "subTab": "lockScreen" },
    { "label": "Lock screen dim", "description": "How dark the dim overlay is when locked", "tab": "lockPower", "subTab": "lockScreen" },
    { "label": "Lock screen wallpaper", "description": "Custom wallpaper for the lock screen", "tab": "lockPower", "subTab": "lockScreen", "keywords": "image path" },
    { "label": "Lock screen status row", "description": "Battery, network, volume and notification chips", "tab": "lockPower", "subTab": "lockScreen", "keywords": "battery network volume notifications" },
    { "label": "Lock screen grace period", "description": "Seconds where Enter unlocks without a password", "tab": "lockPower", "subTab": "unlocking", "keywords": "grace password" },
    { "label": "Lock screen failed attempts", "description": "Max wrong attempts and lockout duration", "tab": "lockPower", "subTab": "unlocking", "keywords": "lockout brute force" },
    { "label": "Lock screen monitors", "description": "Which screens show the interactive unlock form", "tab": "lockPower", "subTab": "lockMonitors", "keywords": "interactive" },

    // ---- Notifications ----
    { "label": "Notifications", "description": "Master switch for the live notification popups", "tab": "notifications", "subTab": "general", "keywords": "notif enable" },
    { "label": "Do not disturb", "description": "Suppress new popups (still logged to history)", "tab": "notifications", "subTab": "general", "keywords": "dnd mute quiet" },
    { "label": "Notification position", "description": "Screen corner the popups appear in", "tab": "notifications", "subTab": "general", "keywords": "corner placement" },
    { "label": "Max visible notifications", "description": "How many popups stack before collapsing", "tab": "notifications", "subTab": "general" },
    { "label": "Notification durations", "description": "Auto-dismiss time per urgency, respect app timeout", "tab": "notifications", "subTab": "duration", "keywords": "auto dismiss timeout" },
    { "label": "Notification history", "description": "History size cap and retention", "tab": "notifications", "subTab": "history", "keywords": "log retention limit" },

    // ---- Idle ----
    { "label": "Idle handling", "description": "Screen off, lock and suspend timeouts", "tab": "lockPower", "subTab": "idle", "keywords": "timeout dim lock suspend dpms" },
    { "label": "Idle grace delay", "description": "Activity grace before an idle stage fires", "tab": "lockPower", "subTab": "idle" },
    { "label": "Idle commands", "description": "Override the commands for screen off, lock and suspend", "tab": "lockPower", "subTab": "idle", "keywords": "command resume" },
    { "label": "Custom idle commands", "description": "Arbitrary commands with their own timeouts", "tab": "lockPower", "subTab": "idleCommands", "keywords": "custom timeouts" },

    // ---- Hooks ----
    { "label": "Hooks", "description": "Master switch for all pre/post-action shell hooks", "tab": "advanced", "subTab": "hooks", "keywords": "scripts enable" },
    { "label": "Hook placeholders", "description": "What $1/$2/$3 mean in each hook", "tab": "advanced", "subTab": "hooks", "keywords": "variables args" },
    { "label": "Startup hook", "description": "Shell command run once when crux boots", "tab": "advanced", "subTab": "hookCommands", "keywords": "on start boot" },
    { "label": "Wallpaper hook", "description": "Shell command run when the wallpaper changes", "tab": "advanced", "subTab": "hookCommands", "keywords": "wallpaper changed" },
    { "label": "Color generation hook", "description": "Shell command run after matugen regenerates colors", "tab": "advanced", "subTab": "hookCommands", "keywords": "colors generated matugen" },
    { "label": "Dark mode hook", "description": "Shell command run when dark/light mode switches", "tab": "advanced", "subTab": "hookCommands", "keywords": "theme toggle" },
    { "label": "Lock/unlock hooks", "description": "Shell commands run when the screen locks and unlocks", "tab": "advanced", "subTab": "hookCommands", "keywords": "screen lock unlock" },
    { "label": "Session hook", "description": "Shell command run before power-menu actions", "tab": "advanced", "subTab": "hookCommands", "keywords": "power menu action" }
  ]
}
