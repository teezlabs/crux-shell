import Quickshell.Io

// Which session actions appear, what they are called, which need confirming, and the user's own actions.
JsonObject {
    property list<string> enabledActions: ["Lock", "Suspend", "Logout", "Reboot", "Shutdown"]
    property list<string> confirmActions: ["Logout", "Reboot", "Shutdown"]
    property var actionNames: ({}) // {"Suspend": "Sleep"}: shown names for the built-in actions, on the lock screen too
    property list<var> customActions: [] // [{ "label": "Windows", "key": "W", "command": "...", "confirm": true }]
    property int confirmWindowMs: 2500 // how long a "confirm" action stays armed after the first tap
}
