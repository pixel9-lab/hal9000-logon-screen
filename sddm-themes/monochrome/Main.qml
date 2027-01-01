import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.15
import QtMultimedia
import "Components"

Item {
  id: root
  height: Screen.height
  width: Screen.width
  Rectangle {
    id: background
    anchors.fill: parent
    height: parent.height
    width: parent.width
    z: 0
    color: config.bgDefault
  }
  Image {
    id: backgroundImage
    anchors.fill: parent
    height: parent.height
    width: parent.width
    fillMode: Image.PreserveAspectCrop
    visible: config.CustomBackground == "true" ? true : false
    z: 1
    source: config.Background
    asynchronous: false
    cache: true
    mipmap: true
    clip: true
  }
  // 2001: A Space Odyssey (1968) — HAL 9000 monitoring sequence.
  // Source: BDMV/STREAM/00317.m2ts, remuxed (video-only, no re-encode) to hal9000.mp4.
  // Loops forever, silent; hidden if the file fails to load so the
  // solid/image background below shows through instead.
  MediaPlayer {
    id: halPlayer
    source: "hal9000.mp4"
    autoPlay: true
    loops: MediaPlayer.Infinite
    videoOutput: halVideo.videoSink
    onErrorOccurred: console.warn("hal9000.mp4 playback error: " + errorString)
  }
  VideoOutput {
    id: halVideo
    anchors.fill: parent
    fillMode: VideoOutput.PreserveAspectCrop
    endOfStreamPolicy: VideoOutput.KeepLastFrame
    visible: halPlayer.playbackState === MediaPlayer.PlayingState
    z: 2
  }
  // 2001 minimal HAL port (2027-01-01): readability veil — subtle
  // top/bottom darkening so chrome stays legible over the footage.
  Rectangle {
    anchors.fill: parent
    z: 2
    gradient: Gradient {
      GradientStop { position: 0.00; color: "#59000000" }
      GradientStop { position: 0.22; color: "#00000000" }
      GradientStop { position: 0.72; color: "#00000000" }
      GradientStop { position: 1.00; color: "#80000000" }
    }
  }
  // 2001 minimal HAL port (2027-01-01): camera status — pulsing red
  // dot, top left. The only ornament; the footage is the interface.
  Item {
    id: halStatus
    anchors.top: parent.top
    anchors.left: parent.left
    anchors.margins: 24
    height: 12
    z: 3
    Rectangle {
      id: halDot
      anchors.verticalCenter: parent.verticalCenter
      width: 8
      height: 8
      radius: 4
      color: config.halRed
      SequentialAnimation on opacity {
        loops: Animation.Infinite
        NumberAnimation { from: 1; to: 0.25; duration: 800; easing.type: Easing.InOutQuad }
        NumberAnimation { from: 0.25; to: 1; duration: 800; easing.type: Easing.InOutQuad }
      }
    }
    Text {
      anchors.verticalCenter: parent.verticalCenter
      anchors.left: halDot.right
      anchors.leftMargin: 10
      text: "HAL 9000 · ALL SYSTEMS NOMINAL"
      color: config.textDim
      font.family: config.Font
      font.pixelSize: 10
      font.capitalization: Font.AllUppercase
    }
  }
  Item {
    id: mainPanel
    z: 3
    anchors {
      fill: parent
      leftMargin: Screen.width * 0.02
      rightMargin: Screen.width * 0.02
      bottomMargin: Screen.height * 0.02
    }
    Clock {
      id: time
      visible: config.ClockEnabled == "true" ? true : false
    }
    LoginPanel {
      id: loginPanel
      anchors.fill: parent
    }
  }
}