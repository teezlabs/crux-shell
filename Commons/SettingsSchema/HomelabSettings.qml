import Quickshell.Io

// Legacy: Homelab is a plugin now. Only read once, by Plugins.adoptIncluded().
JsonObject {
    property list<string> hosts: [] // "name=address", in display order
    property string dashboardUrl: ""
}
