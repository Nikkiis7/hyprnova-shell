import QtQuick

Rectangle {
    id: c
    property var segments: []
    property int hpad: 8
    property int fontSize: 20
    property bool dim: false
    property string extra: ""
    property string art: ""
    property var bars: []
    readonly property bool artReady: artImg.status === Image.Ready
    signal clicked()
    signal rightClicked()
    signal scrolled(real dy)

    readonly property bool hov: ma.containsMouse
    readonly property bool solid: Settings.moduleOpacity > 60
    readonly property color ink: Colors.light ? Qt.darker(Colors.accent, 1.7) : Colors.accent

    height: Settings.chipH
    width: hpad * 2 + row.implicitWidth + extraBox.width
    radius: Settings.moduleRadius
    color: hov ? Colors.accent : Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, Settings.moduleOpacity / 100)
    opacity: dim ? 0.55 : 1
    Behavior on color { ColorAnimation { duration: Math.round(150 * Settings.animMul) } }

    Item {
        id: cavaLayer
        visible: c.bars.length > 0
        anchors.fill: parent
        anchors.leftMargin: c.radius * 0.5
        anchors.rightMargin: c.radius * 0.5
        readonly property real gap: 2
        readonly property real bw: c.bars.length > 0 ? (width - gap * (c.bars.length - 1)) / c.bars.length : 0
        Repeater {
            model: c.bars
            Rectangle {
                required property var modelData
                required property int index
                x: index * (cavaLayer.bw + cavaLayer.gap)
                width: cavaLayer.bw
                height: Math.max(2, (c.height - 4) * 0.85 * modelData / 100)
                anchors.bottom: parent.bottom
                radius: 1.5
                color: (c.hov || c.solid) ? Qt.rgba(Colors.onAccent.r, Colors.onAccent.g, Colors.onAccent.b, 0.30)
                                          : Qt.rgba(Colors.accent.r, Colors.accent.g, Colors.accent.b, 0.60)
                Behavior on height { NumberAnimation { duration: 60 } }
            }
        }
    }

    Row {
        id: row
        x: c.hpad
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
        Image {
            id: artImg
            visible: c.artReady
            width: c.height - 10
            height: width
            anchors.verticalCenter: parent.verticalCenter
            source: c.art
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
            sourceSize.width: 96
            sourceSize.height: 96
        }
        Repeater {
            model: c.segments
            Text {
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.t
                font.family: Settings.fontFamily
                font.pixelSize: Math.round((modelData.s ? modelData.s : c.fontSize) * Settings.fontScale * Settings.bs)
                color: (c.hov || c.solid) ? Colors.onAccent
                     : (modelData.c ? modelData.c : (modelData.a ? c.ink : Colors.text))
            }
        }
    }

    Item {
        id: extraBox
        anchors.left: row.right
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height
        clip: true
        width: (c.hov && c.extra !== "") ? extraText.implicitWidth : 0
        Behavior on width { NumberAnimation { duration: Math.round(200 * Settings.animMul); easing.type: Easing.OutCubic } }
        Text {
            id: extraText
            anchors.verticalCenter: parent.verticalCenter
            text: c.extra
            font.family: Settings.fontFamily
            font.pixelSize: Math.round(c.fontSize * Settings.fontScale * Settings.bs)
            color: (c.hov || c.solid) ? Colors.onAccent : Colors.text
        }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => { if (mouse.button === Qt.RightButton) c.rightClicked(); else c.clicked() }
        onWheel: wheel => c.scrolled(wheel.angleDelta.y)
    }
}
