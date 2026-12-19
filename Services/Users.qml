pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Local accounts. Every change goes through pkexec, so it always asks for a password; nothing here runs as root itself.
Singleton {
  id: root

  readonly property string me: Quickshell.env("USER") || ""
  // [{name, fullName, admin}] for ordinary accounts.
  property var accounts: []
  property string hostName: ""
  readonly property var mine: root.accounts.find(a => a.name === root.me) || null
  readonly property int adminCount: root.accounts.filter(a => a.admin).length
  readonly property bool busy: runner.running

  function validName(name: string): bool {
    return /^[a-z_][a-z0-9_-]{0,31}$/.test(name) && !root.accounts.some(a => a.name === name);
  }

  function refresh(): void {
    reader.running = true;
  }

  function run(argv: var): void {
    if (runner.running)
      return;
    runner.command = argv;
    runner.running = true;
  }

  // Passwords are typed into a terminal, never into the shell.
  function changePassword(name: string): void {
    root.run(name === root.me ? ["kitty", "-e", "passwd"] : ["kitty", "-e", "pkexec", "passwd", "--", name]);
  }
  function addAccount(name: string): void {
    if (root.validName(name))
      root.run(["kitty", "-e", "pkexec", "sh", "-c", "useradd -m -- \"$1\" && passwd -- \"$1\"", "sh", name]);
  }
  function setAdmin(name: string, admin: bool): void {
    if (admin || root.adminCount > 1)
      root.run(["pkexec", "gpasswd", admin ? "-a" : "-d", name, "wheel"]);
  }
  // The home folder is always kept.
  function remove(name: string): void {
    const a = root.accounts.find(x => x.name === name);
    if (a && name !== root.me && !(a.admin && root.adminCount < 2))
      root.run(["pkexec", "userdel", "--", name]);
  }
  function setFullName(fullName: string): void {
    const clean = fullName.replace(/[:,\n]/g, "").trim();
    if (root.mine && clean !== root.mine.fullName)
      root.run(["pkexec", "usermod", "-c", clean, "--", root.me]);
  }
  function setHostName(name: string): void {
    if (/^[a-zA-Z0-9]([a-zA-Z0-9-]{0,62})$/.test(name) && name !== root.hostName)
      root.run(["pkexec", "hostnamectl", "set-hostname", name]);
  }

  Process {
    id: runner
    onExited: root.refresh()
  }

  Process {
    id: reader
    command: ["sh", "-c", "uname -n; getent group wheel | cut -d: -f4; getent passwd"]
    stdout: StdioCollector {
      onStreamFinished: {
        const lines = text.split("\n");
        root.hostName = lines[0];
        const admins = lines[1].split(",");
        root.accounts = lines.slice(2).map(l => l.split(":")).filter(f => f.length === 7 && +f[2] >= 1000 && +f[2] < 60000).map(f => ({
              "name": f[0],
              "fullName": f[4].split(",")[0],
              "admin": admins.indexOf(f[0]) !== -1
            }));
      }
    }
  }

  Component.onCompleted: root.refresh()
}
