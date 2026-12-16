pragma Singleton

import QtQuick
import Quickshell

// The one VPN switch: the NetworkManager VPN if a profile exists, else Tailscale.
Singleton {
  id: root

  readonly property bool useNm: NetworkManager.vpnConnections.length > 0
  readonly property bool available: useNm || Tailscale.available
  readonly property bool active: useNm ? NetworkManager.activeVpn !== null : Tailscale.running
  readonly property bool busy: useNm ? NetworkManager.busy : Tailscale.busy
  readonly property string status: !available ? "Not set up" : busy ? (active ? "Disconnecting…" : "Connecting…") : active ? "Connected" : "Off"
  readonly property string symbol: active ? "vpn_lock" : "vpn_key_off"

  function toggle(): void {
    if (useNm)
      NetworkManager.toggleVpn();
    else
      Tailscale.toggle();
  }
}
