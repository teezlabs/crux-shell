import Quickshell.Io

// Plugin sources, which included plugins are on, and what plugins saved.
JsonObject {
    property list<var> sources: [] // [{ "url": "...", "name": "...", "enabled": true }]
    property list<string> enabled: [] // included plugins (crux's own plugins/ directory) that are turned on
    property var config: ({}) // {pluginId: {...}}, through Plugins.config() and Plugins.save()
    property bool adopted: false // migration flag: true once Hue and Homelab users were moved to the plugins
}
