import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.2

Item {
  property var user: userField.text
  property var password: passwordField.text
  property var session: sessionPanel.session
  // 2001: username field hidden by default; "Switch User" (bottom right) reveals it
  property bool showUserField: false
  property var inputHeight: 144
  property var inputWidth: 256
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
        Layout.preferredHeight: 30
        onAccepted: loginButton.clicked()
      }
      Button {
        id: loginButton
        Layout.preferredWidth: 30
        Layout.preferredHeight: 30
        enabled: user != "" && password != "" ? true : false
        hoverEnabled: true
        icon {
          source: Qt.resolvedUrl("../icons/login.svg")
          color: config.textDefault
        }
        background: Rectangle {
          id: buttonBackground
          gradient: Gradient {
            GradientStop { id: gradientStop0; position: 0.0; color: config.buttonBgNormal }
            GradientStop { id: gradientStop1; position: 1.0; color: config.buttonBgNormal }
          }
          border.color: config.buttonBorderNormal
          border.width: 1
          radius: 2
          opacity: config.opacityDefault
        }
        states: [
          State {
            name: "pressed"
            when: loginButton.down
            PropertyChanges {
              target: buttonBackground
              border.color: config.buttonBorderPressed
              opacity: 1
            }
            PropertyChanges {
              target: gradientStop0
              color: config.buttonBgPressed
            }
            PropertyChanges {
              target: gradientStop1
              color: config.buttonBgPressed
            }
          },
          State {
            name: "hovered"
            when: loginButton.hovered
            PropertyChanges {
              target: buttonBackground
              border.color: config.buttonBorderHovered
              opacity: 1
            }
            PropertyChanges {
              target: gradientStop0
              color: config.buttonBgHovered0
            }
            PropertyChanges {
              target: gradientStop1
              color: config.buttonBgHovered1
            }
          },
          State {
            name: "enabled"
            when: loginButton.enabled
            PropertyChanges {
              target: buttonBackground
            }
            PropertyChanges {
              target: buttonBackground
            }
          }
        ]
        transitions: Transition {
          PropertyAnimation {
            properties: "color"
            duration: 300
          }
        }
        onClicked: {
          sddm.login(user, password, session)
        }
      }
    }
  }
  Connections {
    target: sddm

    function onLoginFailed() {
      passwordField.text = ""
      passwordField.focus = true
    }
  }
}
