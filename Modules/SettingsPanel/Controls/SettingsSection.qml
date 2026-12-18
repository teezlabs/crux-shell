import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Widgets

// An accent title over plain rows; the panel itself is the only surface.
ColumnLayout {
  id: root

  property string title: ""
  property string description: ""
  default property alias content: inner.children

  spacing: Tokens.spaceLg
  Layout.fillWidth: true

  ColumnLayout {
    visible: root.title !== "" || root.description !== ""
    spacing: Tokens.spaceSm
    Layout.fillWidth: true

    NText {
      visible: root.title !== ""
      text: root.title
      color: Colors.primary
    }

    NText {
      visible: root.description !== ""
      text: root.description
      color: Colors.labelText
      size: NText.Size.Caption
      wrapMode: Text.WordWrap
      Layout.fillWidth: true
    }
  }

  ColumnLayout {
    id: inner
    Layout.fillWidth: true
    spacing: Tokens.spaceLg
  }
}
