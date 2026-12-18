import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Widgets

// Search over the page tree, with the open group expanded; typing swaps in matches.
ColumnLayout {
  id: panel

  // Supplied by SettingsWindow, which owns the search state.
  property var tabs: []
  property var searchResults: []
  property string searchQuery: ""
  property string activeTab: ""
  property string activePage: ""
  // Signals rather than writes, which would break the window's bindings.
  signal jumpToSearchHit(var entry)
  signal searchQueryEdited(string text)
  // An empty page opens the group's first one.
  signal pageSelected(string tab, string page)

  readonly property int pageRowHeight: 26

  // Search hit picked by the arrow keys; Return opens it.
  property int selectedIndex: 0
  onSearchResultsChanged: selectedIndex = 0

  function focusSearch(): void {
    searchInput.forceActiveFocus();
    searchInput.selectAll();
  }

  function moveSelection(step: int): void {
    if (panel.searchResults.length === 0)
      return;
    panel.selectedIndex = Math.max(0, Math.min(panel.searchResults.length - 1, panel.selectedIndex + step));
    const item = resultsRepeater.itemAt(panel.selectedIndex);
    if (!item)
      return;
    const top = item.y + resultsCol.y;
    const bottom = top + item.height;
    if (top < scrollView.contentY)
      scrollView.contentY = top;
    else if (bottom > scrollView.contentY + scrollView.height)
      scrollView.contentY = bottom - scrollView.height;
  }

  spacing: 0

  // A row's accent mark, as on the bar's workspaces.
  component EdgeMark: Rectangle {
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    width: Tokens.borderMarker
    height: parent.height - 12
    color: Colors.primary
  }

  Item {
    id: searchBox
    Layout.fillWidth: true
    Layout.topMargin: Tokens.spaceMd
    Layout.preferredHeight: 44

    NIcon {
      anchors.left: parent.left
      anchors.leftMargin: 18
      anchors.verticalCenter: parent.verticalCenter
      width: 16
      height: 16
      iconName: "search"
      color: searchInput.activeFocus ? Colors.primary : Colors.labelText
    }

    NText {
      anchors.right: parent.right
      anchors.rightMargin: 18
      anchors.verticalCenter: parent.verticalCenter
      visible: searchInput.text === "" && !searchInput.activeFocus
      text: "/"
      color: Colors.labelText
      size: NText.Size.BodySm
    }

    TextInput {
      id: searchInput
      anchors.fill: parent
      anchors.leftMargin: 46
      anchors.rightMargin: 8
      verticalAlignment: TextInput.AlignVCenter
      color: Colors.surfaceText
      font.family: Tokens.fontFamily
      font.pixelSize: Tokens.bodySmSize
      clip: true
      text: panel.searchQuery
      onTextChanged: panel.searchQueryEdited(text)
      Keys.onDownPressed: panel.moveSelection(1)
      Keys.onUpPressed: panel.moveSelection(-1)
      Keys.onReturnPressed: if (panel.searchResults.length > 0)
        panel.jumpToSearchHit(panel.searchResults[panel.selectedIndex])
      Keys.onEnterPressed: if (panel.searchResults.length > 0)
        panel.jumpToSearchHit(panel.searchResults[panel.selectedIndex])

      NText {
        visible: searchInput.text === "" && !searchInput.activeFocus
        text: "Search"
        color: Colors.labelText
        size: NText.Size.BodySm
        verticalAlignment: Text.AlignVCenter
        anchors.fill: parent
      }
    }
  }

  Flickable {
    id: scrollView
    layer.enabled: scrollFade.active
    layer.effect: MultiEffect {
      maskEnabled: true
      maskSource: scrollFade
      maskThresholdMin: 0.5
      maskSpreadAtMin: 1
    }
    NSmoothWheel {
      flickable: scrollView
    }
    NScrollFade {
      id: scrollFade
      flickable: scrollView
    }
    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.bottomMargin: Tokens.spaceLg
    clip: true
    contentWidth: width
    contentHeight: panel.searchQuery.trim() === "" ? treeCol.implicitHeight : resultsCol.implicitHeight

    ColumnLayout {
      id: treeCol
      width: parent.width
      spacing: 0
      visible: panel.searchQuery.trim() === ""

      Repeater {
        model: panel.tabs

        delegate: ColumnLayout {
          id: group
          required property var modelData
          required property int index
          readonly property bool open: panel.activeTab === modelData.id
          readonly property bool startsSection: index > 0 && panel.tabs[index - 1].section !== modelData.section
          Layout.fillWidth: true
          Layout.topMargin: startsSection ? Tokens.spaceLg : 0
          spacing: 0

          Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 32

            EdgeMark {
              visible: group.open && group.modelData.pages.length === 0
            }

            NIcon {
              id: groupIcon
              anchors.left: parent.left
              anchors.leftMargin: 18
              anchors.verticalCenter: parent.verticalCenter
              width: 16
              height: 16
              iconName: group.modelData.icon
              color: groupLabel.color
            }

            NText {
              id: groupLabel
              anchors.left: groupIcon.right
              anchors.leftMargin: Tokens.spaceLg
              anchors.right: parent.right
              anchors.rightMargin: Tokens.spaceMd
              anchors.verticalCenter: parent.verticalCenter
              text: group.modelData.label
              color: group.open ? Colors.primary : (groupHover.hovered ? Colors.surfaceText : Colors.surfaceTextMuted)
              size: NText.Size.BodySm
            }

            HoverHandler {
              id: groupHover
              cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
              onTapped: panel.pageSelected(group.modelData.id, "")
            }
          }

          Item {
            Layout.fillWidth: true
            // Counted, since a hidden Column reports no height and would never open.
            Layout.preferredHeight: group.open ? group.modelData.pages.length * panel.pageRowHeight : 0
            visible: Layout.preferredHeight > 0
            clip: true

            Behavior on Layout.preferredHeight {
              NumberAnimation {
                duration: Tokens.durationPanel
                easing.type: Tokens.easingPanel
              }
            }

            Column {
              width: parent.width

              Repeater {
                model: group.modelData.pages

                delegate: Item {
                  id: pageRow
                  required property var modelData
                  readonly property bool active: group.open && panel.activePage === modelData.id
                  width: parent.width
                  height: panel.pageRowHeight

                  EdgeMark {
                    visible: pageRow.active
                  }

                  NText {
                    anchors.left: parent.left
                    anchors.leftMargin: 46
                    anchors.right: parent.right
                    anchors.rightMargin: Tokens.spaceMd
                    anchors.verticalCenter: parent.verticalCenter
                    text: pageRow.modelData.label
                    color: pageRow.active ? Colors.primary : (pageHover.hovered ? Colors.surfaceText : Colors.labelText)
                    size: NText.Size.BodySm
                  }

                  HoverHandler {
                    id: pageHover
                    cursorShape: Qt.PointingHandCursor
                  }
                  TapHandler {
                    onTapped: panel.pageSelected(group.modelData.id, pageRow.modelData.id)
                  }
                }
              }
            }
          }
        }
      }
    }

    ColumnLayout {
      id: resultsCol
      width: parent.width
      spacing: 2
      visible: panel.searchQuery.trim() !== ""

      NText {
        tracking: true
        text: panel.searchResults.length === 0 ? "No matches" : panel.searchResults.length + " match" + (panel.searchResults.length === 1 ? "" : "es")
        color: Colors.labelText
        size: NText.Size.LabelXs
        Layout.bottomMargin: 10
        Layout.topMargin: 2
        Layout.leftMargin: 18
      }

      Repeater {
        id: resultsRepeater
        model: panel.searchResults

        delegate: Item {
          id: resultItem
          required property var modelData
          required property int index
          readonly property bool selected: index === panel.selectedIndex
          Layout.fillWidth: true
          height: 40

          Rectangle {
            anchors.fill: parent
            color: resultItem.selected || resultHover.hovered ? Colors.flatFill : "transparent"
          }
          Rectangle {
            visible: resultItem.selected
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: Tokens.borderMarker
            color: Colors.primary
          }

          ColumnLayout {
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            NText {
              text: resultItem.modelData.label
              color: Colors.surfaceText
              size: NText.Size.BodySm
              elide: Text.ElideRight
              Layout.fillWidth: true
            }
            NText {
              text: resultItem.modelData.description
              color: Colors.labelText
              size: NText.Size.Caption
              elide: Text.ElideRight
              Layout.fillWidth: true
            }
          }

          HoverHandler {
            id: resultHover
            cursorShape: Qt.PointingHandCursor
          }
          TapHandler {
            onTapped: panel.jumpToSearchHit(resultItem.modelData)
          }
        }
      }
    }
  }
}
