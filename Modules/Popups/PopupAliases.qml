import QtQuick
import Quickshell
import qs.Commons
import qs.Services

// Every screen-agnostic popup IPC target, instantiated once for the whole shell.
QtObject {
  id: root

  readonly property var names: ["sound", "battery", "bluetooth", "wifi", "microphone", "brightness", "clipboard", "claudeUsage", "notificationHistory", "systemStats", "controlCenter", "sidebar", "settings", "power", "wallpaperBrowser", "launcher", "calendar", "mediaPlayer", "weather", "whatsNew", "setupWizard"]

  readonly property Instantiator aliases: Instantiator {
    model: root.names
    delegate: PopupAlias {
      required property var modelData
      name: modelData
    }
  }

  readonly property Instantiator pluginAliases: Instantiator {
    model: ScriptModel {
      values: Plugins.idsFor("popup")
    }
    delegate: PopupAlias {
      required property var modelData
      name: Plugins.popupName(modelData)
    }
  }
}
