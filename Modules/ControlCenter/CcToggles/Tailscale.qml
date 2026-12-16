import QtQuick
import qs.Commons
import qs.Modules.ControlCenter
import qs.Services

// VPN tile. Keeps its old id so saved layouts still work.
CcTile {
  id: tile
  signal expandRequested(string which)

  symbol: Vpn.symbol
  label: CcToggleRegistry.labelFor("Tailscale")
  status: Vpn.status
  active: Vpn.active
  available: Vpn.available

  Component.onCompleted: Tailscale.refresh()
  onTapped: Vpn.toggle()
}
