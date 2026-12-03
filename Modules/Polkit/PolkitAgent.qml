import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Polkit
import qs.Commons
import qs.Widgets

// Polkit authentication agent; this machine has no other, so pkexec would fail silently without it.
// Real PAM: never trigger it to test (agents/skills/privileged.md).
Item {
  id: root

  property bool submitted: false
  property bool failed: false
  property string message: ""
  property string prompt: ""

  readonly property bool dialogVisible: agent.isActive

  PolkitAgent {
    id: agent
    path: "/org/crux/PolkitAgent"

    onAuthenticationRequestStarted: {
      root.submitted = false;
      root.failed = false;
      syncFromFlow();
      Qt.callLater(function () {
        passwordField.forceFocus();
      });
    }
    onIsActiveChanged: {
      if (isActive)
        syncFromFlow();
      else
        reset();
    }
    onIsRegisteredChanged: {
      if (!isRegistered)
        console.warn("crux polkit agent is not registered; another agent may already be running");
    }
  }

  function syncFromFlow() {
    var flow = agent.flow;
    if (!flow)
      return;
    root.message = String(flow.message || "Authentication is needed");
    root.prompt = String(flow.inputPrompt || "Password");
    root.failed = !!flow.failed;
  }

  function reset() {
    submitted = false;
    failed = false;
    message = "";
    prompt = "";
    passwordField.text = "";
  }

  function submit() {
    var flow = agent.flow;
    if (!flow || !flow.isResponseRequired)
      return;
    submitted = true;
    flow.submit(passwordField.text);
    passwordField.text = "";
  }

  function cancel() {
    var flow = agent.flow;
    passwordField.text = "";
    if (flow)
      flow.cancelAuthenticationRequest();
  }

  Connections {
    target: agent.flow
    function onFailedChanged() {
      root.syncFromFlow();
      if (agent.flow && agent.flow.failed) {
        root.submitted = false;
        passwordField.text = "";
        Qt.callLater(function () {
          passwordField.forceFocus();
        });
      }
    }
    function onAuthenticationSucceeded() {}
    function onAuthenticationRequestCancelled() {}
  }

  PanelWindow {
    id: panel
    visible: root.dialogVisible
    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }
    color: "transparent"
    WlrLayershell.namespace: "crux-polkit"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore

    onVisibleChanged: if (visible)
      fadeIn.restart()

    Item {
      id: content
      anchors.fill: parent

      NumberAnimation {
        id: fadeIn
        target: content
        property: "opacity"
        from: 0
        to: 1
        duration: Tokens.durationPanel
        easing.type: Tokens.easingPanel
      }

      Rectangle {
        anchors.fill: parent
        color: Colors.alpha(Colors.surface, 0.6)
      }

      Chamfer {
        id: card
        anchors.centerIn: parent
        width: 380
        height: column.implicitHeight + Tokens.spaceXl * 2
        chamferSize: Tokens.chamferPanel
        cutTopRight: true
        cutBottomLeft: true
        fillColor: Colors.alpha(Colors.surface, Tokens.panelOpacity)
        strokeColor: root.failed ? Colors.error : Colors.primary
        strokeWidth: Tokens.borderPanel
        // No shadow: the layer blur turns it into a slab under the card (as in PowerMenuWindow).
        rimLight: true

        Item {
          anchors.fill: parent
          focus: true
          Keys.onPressed: function (event) {
            if (event.key === Qt.Key_Escape) {
              root.cancel();
              event.accepted = true;
            }
          }

          ColumnLayout {
            id: column
            anchors.fill: parent
            anchors.margins: Tokens.spaceXl
            spacing: Tokens.spaceLg

            RowLayout {
              Layout.fillWidth: true
              spacing: Tokens.spaceMd

              NSymbol {
                name: "lock"
                filled: true
                size: 18
                color: root.failed ? Colors.error : Colors.primary
              }

              NText {
                text: "AUTHENTICATION REQUIRED"
                tracking: true
                size: NText.Size.Label
                font.weight: Font.DemiBold
                color: root.failed ? Colors.error : Colors.primary
                Layout.fillWidth: true
              }
            }

            NText {
              text: root.message
              size: NText.Size.Body
              color: Colors.surfaceText
              wrapMode: Text.WordWrap
              Layout.fillWidth: true
            }

            NTextInput {
              id: passwordField
              Layout.fillWidth: true
              implicitHeight: 32
              echoMode: TextInput.Password
              placeholderText: root.prompt.replace(/:\s*$/, "")
              fillColor: Colors.surfaceContainer
              enabled: root.dialogVisible && !root.submitted
              onAccepted: root.submit()
            }

            NText {
              visible: root.failed
              text: "Wrong password, try again"
              size: NText.Size.BodySm
              color: Colors.error
              Layout.fillWidth: true
            }

            RowLayout {
              Layout.fillWidth: true
              spacing: Tokens.spaceMd

              NText {
                text: agent.flow ? agent.flow.actionId : ""
                size: NText.Size.LabelXs
                color: Colors.labelText
                elide: Text.ElideRight
                Layout.fillWidth: true
              }

              NButton {
                text: "Cancel"
                onClicked: root.cancel()
              }

              NButton {
                text: root.submitted ? "Checking…" : "Authenticate"
                variant: "accent"
                invertChamfer: true
                enabled: !root.submitted
                onClicked: root.submit()
              }
            }
          }
        }
      }
    }
  }
}
