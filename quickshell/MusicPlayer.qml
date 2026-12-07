import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Io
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
    target: "musicplayer"
    function toggle(): void {
      if (!win.open && Date.now() - win.closedAt < 400) return; win.open = !win.open }
  }

  // prefere o player que está tocando; senão o primeiro da lista
  property var lastActive: null

  property var player: {
    const list = Mpris.players.values
    for (let i = 0; i < list.length; i++) {
      if (list[i].isPlaying) return list[i]
    }
    if (lastActive && list.indexOf(lastActive) >= 0) return lastActive
    return list.length > 0 ? list[0] : null
  }

  onPlayerChanged: if (player && player.isPlaying) lastActive = player

  property bool open: false
  property bool shown: player !== null && open

  property color accent: Colors.accent
  property string fonte: Settings.wFontFamily

  // distância da borda onde o cartão encaixa (mexa aqui para deslocar o cartão)
  property int offX: 184

  visible: shown || card.opacity > 0.01

  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
  exclusionMode: ExclusionMode.Ignore

  // centraliza o cartão no módulo do mpris (Pos.musicC); sem módulo, usa offX
  readonly property bool aligned: Pos.musicC >= 0
  readonly property real scr: win.screen ? (Pos.vert ? win.screen.height : win.screen.width) : 1920
  readonly property real along: Math.max(8, Math.min(scr - (Pos.vert ? win.implicitHeight : win.implicitWidth) - 8, Pos.musicC - (Pos.vert ? win.implicitHeight : win.implicitWidth) / 2))

  anchors {
    top: aligned ? (Pos.vert ? true : Pos.p === "top") : Pos.a("top", "end")
    bottom: aligned ? (Pos.vert ? false : Pos.p === "bottom") : Pos.a("bottom", "end")
    left: aligned ? (Pos.vert ? Pos.p === "left" : true) : Pos.a("left", "end")
    right: aligned ? (Pos.vert ? Pos.p === "right" : false) : Pos.a("right", "end")
  }
  margins {
    top: aligned ? (Pos.vert ? win.along : (Pos.p === "top" ? Pos.gap : 0)) : Pos.m("top", "end", win.offX, "end")
    bottom: aligned ? (Pos.vert ? 0 : (Pos.p === "bottom" ? Pos.gap : 0)) : Pos.m("bottom", "end", win.offX, "end")
    left: aligned ? (Pos.vert ? (Pos.p === "left" ? Pos.gap : 0) : win.along) : Pos.m("left", "end", win.offX, "end")
    right: aligned ? (Pos.vert ? (Pos.p === "right" ? Pos.gap : 0) : 0) : Pos.m("right", "end", win.offX, "end")
  }

  implicitWidth: 230
  implicitHeight: card.height + 8
  color: "transparent"

  // atualiza a barra de progresso enquanto toca
  Timer {
    interval: 1000
    repeat: true
    running: win.player !== null && win.player.isPlaying
    onTriggered: win.player.positionChanged()
  }

  Item {
    anchors.fill: parent
    focus: true
    Keys.onEscapePressed: win.open = false
  }

  Rectangle {
    id: card
    width: parent.width
    height: col.implicitHeight + 24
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
      id: col
      x: 12
      y: 12
      width: parent.width - 24
      spacing: 8

      // capa quadrada
      Rectangle {
        width: parent.width
        height: width
        radius: 8
        color: Colors.surface

        Text {
          anchors.centerIn: parent
          text: Tr.t("󰎆")
          color: win.accent
          font.family: win.fonte
          font.pixelSize: Math.round(48 * Settings.wScale)
        }

        Image {
          anchors.fill: parent
          source: win.player ? win.player.trackArtUrl : ""
          fillMode: Image.PreserveAspectCrop
        }
      }

      Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: win.player ? win.player.trackTitle : ""
        color: Colors.text
        font.family: win.fonte
        font.pixelSize: Math.round(14 * Settings.wScale)
        font.bold: true
        elide: Text.ElideRight
      }

      Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: win.player ? win.player.trackArtist : ""
        color: Colors.textDim
        font.family: win.fonte
        font.pixelSize: Math.round(12 * Settings.wScale)
        elide: Text.ElideRight
      }

      Seekbar {
        width: parent.width
        player: win.player
        accent: win.accent
      }

      Item {
        width: parent.width
        height: 28

        Row {
          anchors.centerIn: parent
          spacing: 8

          Btn {
            icon: "󰒮"
            accent: win.accent
            fonte: win.fonte
            onClicked: if (win.player) win.player.previous()
          }

          Btn {
            icon: (win.player && win.player.isPlaying) ? "󰏤" : "󰐊"
            accent: win.accent
            fonte: win.fonte
            onClicked: if (win.player) win.player.togglePlaying()
          }

          Btn {
            icon: "󰒭"
            accent: win.accent
            fonte: win.fonte
            onClicked: if (win.player) win.player.next()
          }
        }
      }
    }
  }
}
