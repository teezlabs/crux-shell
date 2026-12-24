import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.Commons
import qs.Widgets
import qs.Services

// Notification stack, one card per conversation; cards dismiss on per-urgency timeouts from settings, never for
// resident ones, and never while you're typing a reply.
PanelWindow {
  id: root

  property var targetScreen: null
  screen: targetScreen

  readonly property var notifications: Notifs.notifications
  readonly property int visibleCap: Settings.data.notifications.maxVisible
  readonly property var visibleNotifications: notifications.slice(0, visibleCap)
  readonly property int earlierCount: Math.max(0, notifications.length - visibleCap)
  readonly property string pos: Settings.data.notifications.position
  readonly property string barPos: Settings.isLoaded && root.targetScreen ? Settings.getBarPositionForScreen(root.targetScreen.name) : "top"
  // Clears the bar only on the edge it actually occupies.
  function edgeInset(edge: string): int {
    return root.barPos === edge ? Tokens.barExtent + Tokens.barMargin + 8 : 14;
  }
  readonly property int padTop: root.pos.startsWith("top") ? root.edgeInset("top") : 14
  readonly property int padBottom: root.pos.startsWith("bottom") ? root.edgeInset("bottom") : 14
  readonly property int padLeft: root.pos.endsWith("left") ? root.edgeInset("left") : 14
  readonly property int padRight: root.pos.endsWith("right") ? root.edgeInset("right") : 14

  readonly property bool shownOnThisScreen: Settings.data.notifications.monitors.length === 0 || (root.targetScreen && Settings.data.notifications.monitors.includes(root.targetScreen.name))

  visible: Settings.data.notifications.enabled && !Settings.data.notifications.doNotDisturb && (notifications.length > 0 || root._stackHeight > 0) && root.shownOnThisScreen
  color: "transparent"

  // Sized to the stack and corner-anchored, so empty space never blocks clicks and no mask is needed.
  anchors {
    top: root.pos === "top_left" || root.pos === "top_right"
    bottom: root.pos === "bottom_left" || root.pos === "bottom_right"
    left: root.pos === "top_left" || root.pos === "bottom_left"
    right: root.pos === "top_right" || root.pos === "bottom_right"
  }
  implicitWidth: 388 + root.padLeft + root.padRight
  implicitHeight: root._stackHeight + root.padTop + root.padBottom

  // Grows at once, but shrinks only after the cards have settled: resizing mid-slide stretches them.
  property real _stackHeight: 0
  Timer {
    id: shrink
    interval: Tokens.durationSlide + 50
    onTriggered: root._stackHeight = stack.contentHeight
  }

  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.namespace: "crux-notifications"
  // A reply field needs the keyboard, so take it on click while one is shown.
  readonly property bool anyReply: root.visibleNotifications.some(n => n && n.hasInlineReply)
  WlrLayershell.keyboardFocus: root.anyReply ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore

  ListView {
    id: stack
    // Plain x/y, not conditional anchors, which go stale (docs/qml-gotchas.md).
    x: root.padLeft
    y: root.padTop + (root.pos.startsWith("bottom") ? root._stackHeight - contentHeight : 0)
    width: 388
    // Taller than the window, so every card is built and contentHeight is exact.
    height: root.screen ? root.screen.height : 2000
    spacing: 8
    interactive: false
    onContentHeightChanged: {
      if (contentHeight >= root._stackHeight)
        root._stackHeight = contentHeight;
      else
        shrink.restart();
    }

    // Diffs the list, so cards that stay keep their delegate.
    model: ScriptModel {
      values: root.visibleNotifications
    }

    remove: Transition {
      NumberAnimation {
        property: "opacity"
        to: 0
        duration: Tokens.durationQuick
        easing.type: Tokens.easingQuick
      }
    }
    displaced: Transition {
      NumberAnimation {
        property: "y"
        duration: Tokens.durationSlide
        easing.type: Tokens.easingSlide
      }
    }

    delegate: Item {
      id: card
      required property var modelData
      required property int index
      // The bottom card carries the stack's footer: how many are hidden, and clear all.
      readonly property bool hasFooter: card.index === root.visibleNotifications.length - 1 && root.notifications.length > 1
      width: stack.width
      height: cardColumn.implicitHeight + 24

      // Keeps a dismissed notification readable while its card fades out.
      RetainableLock {
        object: card.modelData
        locked: true
      }
      property bool closed: false
      Connections {
        target: card.modelData
        function onClosed(): void {
          card.closed = true;
        }
      }

      // Fade and scale in; position is owned by the ListView.
      opacity: 0
      scale: 0.96
      Component.onCompleted: enterAnim.start()

      ParallelAnimation {
        id: enterAnim
        NumberAnimation {
          target: card
          property: "opacity"
          to: 1
          duration: Tokens.durationSlide
          easing.type: Tokens.easingSlide
        }
        NumberAnimation {
          target: card
          property: "scale"
          to: 1
          duration: Tokens.durationSlide
          easing.type: Tokens.easingSlide
        }
      }

      readonly property int urgencyLevel: modelData.urgency
      readonly property color urgencyColor: urgencyLevel === NotificationUrgency.Critical ? Colors.primary : (urgencyLevel === NotificationUrgency.Low ? Colors.outline : Colors.tertiary)

      Timer {
        readonly property int _urgencySec: card.urgencyLevel === NotificationUrgency.Critical ? Settings.data.notifications.criticalUrgencyDurationSec : (card.urgencyLevel === NotificationUrgency.Low ? Settings.data.notifications.lowUrgencyDurationSec : Settings.data.notifications.normalUrgencyDurationSec)
        // An app's own positive expireTimeout wins when respectAppExpireTimeout is on.
        readonly property int _effectiveMs: (Settings.data.notifications.respectAppExpireTimeout && card.modelData && card.modelData.expireTimeout > 0) ? card.modelData.expireTimeout : _urgencySec * 1000
        running: card.modelData && !card.closed && !card.modelData.resident && _effectiveMs > 0 && !replyField.inputFocused && replyField.text === ""
        interval: _effectiveMs
        onTriggered: if (card.modelData)
          card.modelData.dismiss()
      }

      NPlate {
        anchors.fill: parent
        chamferSize: Tokens.chamferModule
        fillColor: Colors.alpha(Colors.mix(Colors.surfaceContainerHigh, Colors.primary, 0.08), Settings.data.notifications.backgroundOpacity)
        // Urgency shows in the outline, which follows the chamfer; a side stripe would cut across it.
        strokeColor: card.urgencyLevel === NotificationUrgency.Critical ? card.urgencyColor : Settings.data.bar.showBorder ? Colors.barLine : "transparent"
        strokeWidth: Tokens.borderModule
        shadow: true
        shadowBlur: Tokens.shadowBlurCard
        shadowOpacity: Tokens.shadowOpacityCard
        shadowOffset: Tokens.shadowOffsetCard
        rimLight: true
        rimOpacity: Tokens.rimOpacityCard
      }

      // The "default" action has no button: clicking the message runs it, as apps expect.
      readonly property var defaultAction: (card.modelData.actions || []).find(a => a.identifier === "default") || null
      readonly property var buttonActions: (card.modelData.actions || []).filter(a => a.identifier !== "default" && a.identifier !== "inline-reply")

      // Stops above the reply field and buttons, so a press there never counts as a click on the message.
      MouseArea {
        width: parent.width
        height: cardColumn.y + (card.modelData.hasInlineReply ? replyRow.y : buttonRow.y)
        enabled: card.defaultAction !== null
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: card.defaultAction.invoke()
      }

      ColumnLayout {
        id: cardColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 12
        anchors.leftMargin: 16
        spacing: 4

        RowLayout {
          Layout.fillWidth: true
          NText {
            tracking: true
            text: (card.modelData.appName || "").toUpperCase()
            color: Colors.primary
            size: NText.Size.LabelXs
          }
          Item {
            Layout.fillWidth: true
          }
          NText {
            text: "NOW"
            color: Colors.labelText
            size: NText.Size.LabelXs
          }
        }

        NText {
          Layout.fillWidth: true
          text: card.modelData.summary || ""
          color: Colors.surfaceText
          size: NText.Size.BodySm
          font.weight: Font.DemiBold
          elide: Text.ElideRight
        }

        // Earlier messages of this conversation, oldest first, above the newest.
        Repeater {
          model: {
            const thread = Notifs.threadFor(Notifs.conversationKey(card.modelData), 4);
            return thread.slice(0, Math.max(0, thread.length - 1));
          }

          delegate: NText {
            required property var modelData
            Layout.fillWidth: true
            text: (modelData.own ? "You: " : "") + modelData.body.replace(/<[^>]*>/g, "").replace(/\n/g, " ")
            color: modelData.own ? Colors.primary : Colors.labelText
            size: NText.Size.Caption
            elide: Text.ElideRight
            maximumLineCount: 1
          }
        }

        NText {
          Layout.fillWidth: true
          visible: (card.modelData.body || "") !== ""
          text: card.modelData.body || ""
          color: Colors.surfaceTextMuted
          size: NText.Size.BodySm
          wrapMode: Text.WordWrap
          maximumLineCount: 3
          elide: Text.ElideRight
        }

        // Inline reply, for chat apps that offer it.
        RowLayout {
          id: replyRow
          visible: !!card.modelData.hasInlineReply
          Layout.fillWidth: true
          Layout.topMargin: 4
          spacing: Tokens.spaceSm

          NTextInput {
            id: replyField
            Layout.fillWidth: true
            height: 28
            placeholderText: card.modelData.inlineReplyPlaceholder || "Reply"
            onAccepted: Notifs.reply(card.modelData, text)
          }
          NButton {
            text: "Send"
            enabled: replyField.text.trim() !== ""
            onClicked: Notifs.reply(card.modelData, replyField.text)
          }
        }

        RowLayout {
          id: buttonRow
          Layout.fillWidth: true
          Layout.topMargin: 4
          spacing: Tokens.spaceSm

          Repeater {
            model: card.buttonActions
            delegate: NButton {
              required property var modelData
              required property int index
              Layout.fillWidth: true
              text: modelData.text
              variant: index === 0 ? "accent" : "neutral"
              onClicked: modelData.invoke()
            }
          }

          NButton {
            Layout.fillWidth: true
            text: "Dismiss"
            onClicked: card.modelData.dismiss()
          }
        }

        RowLayout {
          visible: card.hasFooter
          Layout.fillWidth: true
          Layout.topMargin: 4
          spacing: Tokens.spaceMd

          Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Tokens.borderDivider
            color: Colors.outlineVariant
          }
          NText {
            tracking: true
            visible: root.earlierCount > 0
            text: root.earlierCount + " EARLIER"
            color: Colors.labelText
            size: NText.Size.LabelXs
          }
          NText {
            tracking: true
            text: "CLEAR ALL"
            color: clearHover.hovered ? Colors.primary : Colors.alpha(Colors.primary, 0.8)
            size: NText.Size.LabelXs

            HoverHandler {
              id: clearHover
              cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
              onTapped: Notifs.clearAll()
            }
          }
        }
      }
    }
  }
}
