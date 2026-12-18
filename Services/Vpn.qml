pragma Singleton

import QtQuick
import Quickshell

// The one VPN switch: the NetworkManager VPN if a profile exists, else the first plugin whose Service.qml offers `vpn`:
// {available, active, busy, watched, refresh(), toggle()}.
Singleton {
  id: root

  // Surfaces showing the state; a plugin only samples while there are some.
  property int watchers: 0

  readonly property var provider: Object.values(Plugins.services).map(s => s.vpn).find(v => !!v) || null
  readonly property bool useNm: NetworkManager.vpnConnections.length > 0
  readonly property bool available: useNm || (provider !== null && provider.available)
  readonly property bool active: useNm ? NetworkManager.activeVpn !== null : provider !== null && provider.active
  readonly property bool busy: useNm ? NetworkManager.busy : provider !== null && provider.busy
  readonly property string status: !available ? "Not set up" : busy ? (active ? "Disconnecting…" : "Connecting…") : active ? "Connected" : "Off"
  readonly property string symbol: active ? "vpn_lock" : "vpn_key_off"

  Binding {
    target: root.provider
    property: "watched"
    value: root.watchers > 0
    when: root.provider !== null
  }

  function refresh(): void {
    if (root.provider)
      root.provider.refresh();
  }

  function toggle(): void {
    if (useNm)
      NetworkManager.toggleVpn();
    else if (root.provider)
      root.provider.toggle();
  }
}
