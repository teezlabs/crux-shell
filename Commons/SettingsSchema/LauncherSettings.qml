import Quickshell.Io

// App launcher: fuzzy matching, result cap, and the run-command, SSH, web-search and file prefixes.
JsonObject {
    property bool fuzzyMatch: false // false = the original plain substring filter
    property int resultLimit: 30
    property bool sortByMostUsed: false // empty-query list only -- a real search always sorts by match quality
    property string appUsageCounts: "{}" // JSON-encoded {appId: launchCount}, bumped in LauncherWindow.qml's launch()
    // A query starting with this runs it as a shell command instead of searching apps. "" disables it.
    property string execPrefix: ">"
    // A query starting with this lists SSH hosts; Enter opens one in sshTerminal. "" disables it.
    property string sshPrefix: "@"
    property string sshTerminal: "kitty -e" // ssh <host> is appended
    // A query starting with this searches the web; {} in searchUrl becomes the query. "" disables it.
    property string webPrefix: "?"
    // A query starting with this finds files in the home folder. "" disables it.
    property string filePrefix: "/"
    property string searchUrl: "https://duckduckgo.com/?q={}"
}
