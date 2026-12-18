import QtQuick
import qs.Commons

// Chamfered single-line text field.
Item {
  id: root

  property alias text: input.text
  property alias placeholderText: placeholder.text
  property alias readOnly: input.readOnly
  property alias echoMode: input.echoMode
  property alias inputItem: input
  readonly property bool inputFocused: input.activeFocus
  property bool mono: false
  // Overrides the token family, for font-picker fields previewing their value.
  property string fontFamily: ""
  // Outlined only while focused.
  property bool flat: false
  property color fillColor: root.flat ? Colors.flatFill : Colors.surface
  property real horizontalPadding: 8

  signal editingFinished
  signal accepted
  signal textEdited(string text)

  implicitWidth: 200
  implicitHeight: 28
  opacity: enabled ? 1.0 : 0.5

  function forceFocus(): void {
    input.forceActiveFocus();
  }

  Chamfer {
    anchors.fill: parent
    chamferSize: Tokens.chamferIcon
    cutTopRight: true
    cutBottomLeft: true
    fillColor: root.fillColor
    strokeColor: input.activeFocus ? Colors.primary : (root.flat ? "transparent" : Colors.outline)
    strokeWidth: Tokens.borderModule
  }

  NText {
    id: placeholder
    anchors.fill: input
    visible: input.text === "" && !input.activeFocus
    size: root.flat ? NText.Size.Body : NText.Size.BodySm
    mono: root.mono
    color: root.flat ? Colors.labelText : Colors.disabledText
    verticalAlignment: Text.AlignVCenter
  }

  TextInput {
    id: input
    anchors.fill: parent
    anchors.leftMargin: root.horizontalPadding
    anchors.rightMargin: root.horizontalPadding
    verticalAlignment: TextInput.AlignVCenter
    clip: true
    color: Colors.surfaceText
    selectionColor: Colors.primaryContainer
    selectedTextColor: Colors.primaryContainerText
    font.family: root.fontFamily !== "" ? root.fontFamily : (root.mono ? Tokens.monoFontFamily : Tokens.fontFamily)
    font.pixelSize: root.flat ? Tokens.bodySize : Tokens.bodySmSize
    selectByMouse: true
    onEditingFinished: root.editingFinished()
    onAccepted: root.accepted()
    onTextEdited: root.textEdited(text)
  }
}
