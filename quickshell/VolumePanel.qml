import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Hyprland
import QtQuick

PanelWindow {
  id: win

  property real closedAt: 0

  HyprlandFocusGrab {
    windows: [win]
    active: win.open
    onCleared: {
      win.open = false
      win.closedAt = Date.now()
    }
  }

  IpcHandler {
    target: "volume"
    function toggle(): void {
      if (!win.open && Date.now() - win.closedAt < 400) return; win.open = !win.open }
  }

  PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

  property var sink: Pipewire.defaultAudioSink
  property real vol: (sink && sink.audio) ? sink.audio.volume : 0
  property bool muted: (sink && sink.audio) ? sink.audio.muted : false

  property bool open: false
  property bool shown: open

  property color accent: Colors.accent
  property string fonte: Settings.wFontFamily

  // distância da borda onde o retângulo encaixa (mexa aqui para deslocar)
  property int offX: 170

  function setVol(v) {
    if (sink && sink.audio) sink.audio.volume = Math.max(0, Math.min(1, v))
  }

  function toggleMute() {
    if (sink && sink.audio) sink.audio.muted = !sink.audio.muted
  }

  function iconFor() {
    if (muted || vol <= 0) return "󰖁"
    if (vol < 0.34) return "󰕿"
    if (vol < 0.67) return "󰖀"
    return "󰕾"
  }

  visible: shown || card.opacity > 0.01

  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
  exclusionMode: ExclusionMode.Ignore

  // centraliza o retângulo no módulo de volume (Pos.volC); sem módulo, usa offX
  readonly property bool aligned: Pos.volC >= 0
  readonly property real scr: win.screen ? (Pos.vert ? win.screen.height : win.screen.width) : 1920
  readonly property real along: Math.max(8, Math.min(scr - (Pos.vert ? win.implicitHeight : win.implicitWidth) - 8, Pos.volC - (Pos.vert ? win.implicitHeight : win.implicitWidth) / 2))

  anchors {
    top: aligned ? (Pos.vert ? true : Pos.p === "top") : Pos.a("top", Pos.grp(Settings.volumePlace, "end"))
    bottom: aligned ? (Pos.vert ? false : Pos.p === "bottom") : Pos.a("bottom", Pos.grp(Settings.volumePlace, "end"))
    left: aligned ? (Pos.vert ? Pos.p === "left" : true) : Pos.a("left", Pos.grp(Settings.volumePlace, "end"))
    right: aligned ? (Pos.vert ? Pos.p === "right" : false) : Pos.a("right", Pos.grp(Settings.volumePlace, "end"))
  }
  margins {
    top: aligned ? (Pos.vert ? win.along : (Pos.p === "top" ? Pos.gap : 0)) : Pos.m("top", Pos.grp(Settings.volumePlace, "end"), win.offX, "end")
    bottom: aligned ? (Pos.vert ? 0 : (Pos.p === "bottom" ? Pos.gap : 0)) : Pos.m("bottom", Pos.grp(Settings.volumePlace, "end"), win.offX, "end")
    left: aligned ? (Pos.vert ? (Pos.p === "left" ? Pos.gap : 0) : win.along) : Pos.m("left", Pos.grp(Settings.volumePlace, "end"), win.offX, "end")
    right: aligned ? (Pos.vert ? (Pos.p === "right" ? Pos.gap : 0) : 0) : Pos.m("right", Pos.grp(Settings.volumePlace, "end"), win.offX, "end")
  }

  implicitWidth: 72
  implicitHeight: card.height + 6
  color: "transparent"

  Item {
    anchors.fill: parent
    focus: true
    Keys.onEscapePressed: win.open = false
  }

  Rectangle {
    id: card
    width: parent.width
    height: 232
    radius: Settings.wRadius
    color: Qt.rgba(Colors.card.r, Colors.card.g, Colors.card.b, Settings.uiOpacity)
    border.color: Colors.border
    border.width: Settings.wBorder

    opacity: win.shown ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Math.round(450 * Settings.animMul); easing.type: Easing.OutCubic } }

    transform: Translate {
      y: win.shown ? 0 : -28
      Behavior on y { NumberAnimation { duration: Math.round(450 * Settings.animMul); easing.type: Easing.OutCubic } }
    }

    Column {
      anchors.fill: parent
      anchors.margins: 12
      spacing: 10

      // porcentagem
      Text {
        width: parent.width
        height: 20
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: win.muted ? "mudo" : Math.round(win.vol * 100) + "%"
        color: win.muted ? Colors.textDim : win.accent
        font.family: win.fonte
        font.pixelSize: Math.round(14 * Settings.wScale)
        font.bold: true
      }

      // controle deslizante vertical (enche de baixo para cima)
      Item {
        id: slider
        width: parent.width
        height: parent.height - 20 - 28 - 20

        Rectangle {
          id: track
          anchors.horizontalCenter: parent.horizontalCenter
          width: (area.containsMouse || area.pressed) ? 8 : 6
          height: parent.height
          radius: 4
          color: Colors.surfaceHi
          Behavior on width { NumberAnimation { duration: Math.round(120 * Settings.animMul) } }

          Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            radius: 4
            color: win.muted ? Colors.textFaint : win.accent
            height: parent.height * Math.min(1, win.vol)
            Behavior on height { NumberAnimation { duration: Math.round(80 * Settings.animMul) } }
          }

          Rectangle {
            visible: area.containsMouse || area.pressed
            width: 14
            height: 14
            radius: 7
            color: win.accent
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.max(0, Math.min(parent.height - height, parent.height * (1 - Math.min(1, win.vol)) - height / 2))
          }
        }

        MouseArea {
          id: area
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor

          onPressed: (m) => win.setVol(1 - m.y / height)
          onPositionChanged: (m) => { if (pressed) win.setVol(1 - m.y / height) }
          onWheel: (w) => win.setVol(win.vol + (w.angleDelta.y > 0 ? 0.05 : -0.05))
        }
      }

      // botão de mudo
      Item {
        width: parent.width
        height: 28

        Btn {
          anchors.centerIn: parent
          icon: win.iconFor()
          accent: win.accent
          fonte: win.fonte
          onClicked: win.toggleMute()
        }
      }
    }
  }
}
