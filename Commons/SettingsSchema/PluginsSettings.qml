import Quickshell.Io

// Plugin sources, which included plugins are on, and what plugins saved.
JsonObject {
    property list<var> sources: [] // [{ "url": "...", "name": "...", "enabled": true }]
    property list<string> enabled: [] // included plugins (crux's own plugins/ directory) and local ones with a Service.qml that are turned on
    property var config: ({}) // {pluginId: {...}}, through Plugins.config() and Plugins.save()
    property list<string> adoptedIds: [] // migration: included plugins already checked for someone who used them when they were built in
}
