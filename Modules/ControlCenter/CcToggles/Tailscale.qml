import QtQuick
import qs.Commons
import qs.Modules.ControlCenter
import qs.Services

// VPN tile: toggles the NetworkManager VPN if a profile exists, else Tailscale. Keeps its old id so saved layouts still work.
CcTile {
  id: tile
  signal expandRequested(string which)

  readonly property bool useNm: NetworkManager.vpnConnections.length > 0
  readonly property bool busy: useNm ? NetworkManager.busy : Tailscale.busy

  symbol: tile.active ? "vpn_lock" : "vpn_key_off"
  label: CcToggleRegistry.labelFor("Tailscale")
  status: !tile.available ? "Not set up" : tile.busy ? (tile.active ? "Disconnecting…" : "Connecting…") : tile.active ? "Connected" : "Off"
  active: useNm ? NetworkManager.activeVpn !== null : Tailscale.running
  available: useNm || Tailscale.available

  Component.onCompleted: Tailscale.refresh()
  onTapped: useNm ? NetworkManager.toggleVpn() : Tailscale.toggle()
}
