import QtQuick
import "."

// Offers Tailscale to the Control Center's VPN button (Services/Vpn.qml).
QtObject {
  readonly property var vpn: TailscaleState
}
