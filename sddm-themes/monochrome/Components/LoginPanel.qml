import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.2

Item {
  id: loginPanel
  property var user: userField.text
  property var password: passwordField.text
  property var session: sessionPanel.session
  // 2001: username field hidden by default; "Switch User" (bottom right) reveals it
  property bool showUserField: false
  property var inputHeight: 144
  property var inputWidth: 320
  // 2001 minimal HAL port (2027-01-01): hint line + HAL's refusal on
  // failed logon. Prototype: hal99-proto/prototype.html
  property string hintText: "press enter to logon"
  property bool hintError: false
  Timer {
    id: hintResetTimer
    interval: 3000
    repeat: false
    onTriggered: {
      loginPanel.hintText = "press enter to logon"
      loginPanel.hintError = false
    }
  }
  Rectangle {
    id: loginBackground
    anchors {
      verticalCenter: parent.verticalCenter
      horizontalCenter: parent.horizontalCenter
    }
    height: inputHeight * 1.5
    width: inputWidth * 1.5
    radius: 4
    visible: config.LoginBackground == "true" ? true : false
    color: config.bgDark
    opacity: config.opacityPanel
  }
  Column {
    spacing: 8
    anchors {
      bottom: parent.bottom
      left: parent.left
    }
    PowerButton {
      id: powerButton
    }
    RebootButton {
      id: rebootButton
    }
    // 2001: all three square buttons stacked in the bottom-left corner
    SessionPanel {
      id: sessionPanel
    }
    // 2001: SleepButton removed
    z: 5
  }
  Column {
    spacing: 8
    anchors {
      bottom: parent.bottom
      right: parent.right
    }
    // 2001: gear (session) moved to the bottom-left stack; text-only
    // "Switch User" stays in the bottom-right corner
    Button {
      id: switchUserButton
      height: 32
      implicitWidth: switchUserLabel.implicitWidth + 24
      hoverEnabled: true
      background: Rectangle {
        id: switchUserBackground
        gradient: Gradient {
          GradientStop { id: switchUserStop0; position: 0.0; color: config.buttonBgNormal }
          GradientStop { id: switchUserStop1; position: 1.0; color: config.buttonBgNormal }
        }
        border.color: config.buttonBorderNormal
        border.width: 1
        radius: 2
        opacity: config.opacityDefault
      }
      contentItem: Text {
        id: switchUserLabel
        text: "Switch User"
        font.family: config.Font
        font.pixelSize: config.FontSize
        color: config.textDefault
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
      }
      states: [
        State {
          name: "pressed"
          when: switchUserButton.down
          PropertyChanges { target: switchUserBackground; border.color: config.buttonBorderPressed; opacity: 1 }
          PropertyChanges { target: switchUserStop0; color: config.buttonBgPressed }
          PropertyChanges { target: switchUserStop1; color: config.buttonBgPressed }
        },
        State {
          name: "hovered"
          when: switchUserButton.hovered
          PropertyChanges { target: switchUserBackground; border.color: config.buttonBorderHovered }
          PropertyChanges { target: switchUserStop0; color: config.buttonBgHovered0 }
          PropertyChanges { target: switchUserStop1; color: config.buttonBgHovered1 }
        }
      ]
      transitions: Transition {
        PropertyAnimation {
          properties: "color"
          duration: 300
        }
      }
      onClicked: {
        showUserField = true
        userField.forceActiveFocus()
      }
    }
    z: 5
  }
  Column {
    id: column
    spacing: 8
    z: 5
    width: inputWidth
    anchors {
      verticalCenter: parent.verticalCenter
      // 2001: raised in two steps (2027-01-01 feedback: -120, then again)
      verticalCenterOffset: -240
      horizontalCenter: parent.horizontalCenter
    }
    UserField {
      id: userField
      visible: showUserField
      height: showUserField ? 30 : 0
      width: parent.width
    }
    RowLayout {
      id: row
      spacing: 8
      anchors {
          horizontalCenter: parent.horizontalCenter
      }
      PasswordField {
        id: passwordField
        Layout.preferredWidth: (inputWidth - loginButton.width - row.spacing)
        Layout.preferredHeight: 38
        onAccepted: loginButton.clicked()
      }
      // 2001: ghost arrow — no box, dim icon, brightens on hover
      Button {
        id: loginButton
        Layout.preferredWidth: 30
        Layout.preferredHeight: 30
        enabled: user != "" && password != "" ? true : false
        hoverEnabled: true
        icon {
          source: Qt.resolvedUrl("../icons/login.svg")
          color: loginButton.hovered ? config.textBright : config.textDim
        }
        background: Item {}
        onClicked: {
          sddm.login(user, password, session)
        }
      }
    }
    // 2001: hint line — HAL's voice on refusal
    Text {
      id: hintLine
      width: parent.width
      text: loginPanel.hintText
      color: loginPanel.hintError ? "#c9c9cc" : config.textFaint
      font.family: config.Font
      font.pixelSize: loginPanel.hintError ? 12 : 10
      font.capitalization: loginPanel.hintError ? Font.MixedCase : Font.AllUppercase
      horizontalAlignment: Text.AlignHCenter
    }
  }
  Connections {
    target: sddm

    function onLoginFailed() {
      passwordField.text = ""
      passwordField.focus = true
      // 2001: HAL's refusal — the prototype's beat on the real
      // auth-failure path
      loginPanel.hintText = "i'm afraid i can't do that, dave."
      loginPanel.hintError = true
      hintResetTimer.restart()
    }
  }
}
