import QtQuick 2.15
import QtQuick.Controls 2.15

// 2001 minimal HAL port (2027-01-01): thin-underline password field —
// the approved prototype's field treatment. Hairline baseline, red on
// focus, no box. Prototype: ~/.hermes/cache/scratch/hal99-proto/.
TextField {
  id: passwordField
  focus: true
  selectByMouse: true
  placeholderText: "passphrase"
  placeholderTextColor: config.textFaint
  echoMode: TextInput.Password
  passwordMaskDelay: config.PasswordShowLastLetter
  selectionColor: config.textBright
  renderType: Text.NativeRendering
  font.family: config.Font
  font.pixelSize: config.FontSize
  font.bold: false
  color: config.textBright
  horizontalAlignment: TextInput.AlignHLeft
  bottomPadding: 8
  background: Item {
    id: passFieldBackground
    implicitHeight: 38
    Rectangle {
      id: passLine
      anchors.bottom: parent.bottom
      anchors.left: parent.left
      anchors.right: parent.right
      height: 1
      color: config.hairline
      Behavior on color { ColorAnimation { duration: 200 } }
    }
  }
  states: [
    State {
      name: "hovered"
      when: passwordField.hovered
      PropertyChanges {
        target: passLine
        color: config.lineeditBorderHovered
      }
    },
    State {
      name: "focused"
      when: passwordField.activeFocus
      PropertyChanges {
        target: passLine
        color: config.halRed
      }
    }
  ]
}