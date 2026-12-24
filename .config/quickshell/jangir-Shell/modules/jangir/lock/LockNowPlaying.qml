pragma ComponentBehavior: Bound
import QtQuick
import Qt5Compat.GraphicalEffects

Rectangle {
    id: card
    required property var player
    required property color accent
    required property color base
    required property color ink
    required property var levels
    readonly property bool playing: player?.isPlaying ?? false
    width: 356
    height: 156
    radius: 30
    color: Qt.alpha(base, 0.81)
    border.color: Qt.alpha(accent, 0.18)
    Image {
        id: cover
        x: 17; y: 17
        width: 122; height: width
        source: card.player?.trackArtUrl ?? ""
        sourceSize: Qt.size(256,256)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }
    Item {
        id: mask
        width: 122; height: width
        visible: false
        Canvas {
            anchors.fill: parent
            onPaint: {
                const c = getContext("2d")
                c.fillStyle = "white"
                for (let y=3; y<122; y+=4)
                    for (let x=3; x<122; x+=4)
                        if (Math.hypot(x-61,y-61)<60) c.fillRect(x-1.5,y-1.5,3,3)
            }
        }
    }
    OpacityMask {
        anchors.fill: cover
        source: cover
        maskSource: mask
        rotation: -12
    }
    Text {
        anchors.centerIn: cover
        visible: cover.status !== Image.Ready
        text: "♫"; color: card.accent; font.pixelSize: 56
    }
    component Line: Text {
        x: 155; width: 181
        font.family: "Outfit"
        textFormat: Text.PlainText
        maximumLineCount: 1; elide: Text.ElideRight
        color: card.ink
    }
    Line {
        y: 18; font.pixelSize: 10; font.letterSpacing: 1.6
        color: card.accent
        text: (card.playing ? "NOW PLAYING" : "PAUSED") + "  ·  " + (card.player?.identity ?? "").toUpperCase()
    }
    Line { y: 37; text: card.player?.trackTitle || "Unknown track"; font.pixelSize: 20; font.weight: Font.DemiBold }
    Line { y: 63; text: card.player?.trackArtist ?? ""; font.pixelSize: 14; opacity: 0.72 }
    Row {
        x: 155; y: 86; height: 12; spacing: 3
        Repeater {
            model: 36
            Rectangle {
                required property int index
                anchors.verticalCenter: parent.verticalCenter
                width: 2; radius: 1
                height: 3 + (card.playing ? 9 * Math.min(1,(card.levels[Math.floor(index*card.levels.length/36)] || 0)/700) : 0)
                color: card.accent; opacity: card.playing ? 0.78 : 0.35
                Behavior on height { NumberAnimation { duration: 80 } }
            }
        }
    }
    Rectangle {
        x: 155; y: 106; width: 38; height: width; radius: width/2
        color: transport.containsMouse ? card.ink : card.accent
        opacity: transport.enabled ? 1 : 0.45
        Row {
            visible: card.playing
            anchors.centerIn: parent; spacing: 4
            Repeater { model: 2; Rectangle { width: 4; height: 14; radius: 1; color: card.base } }
        }
        Text {
            visible: !card.playing
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: 1
            text: "▶"
            font.pixelSize: 17
            color: card.base
        }
        MouseArea {
            id: transport
            anchors.fill: parent
            hoverEnabled: true
            enabled: card.playing ? !!card.player?.canPause : !!card.player?.canPlay
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (card.playing) card.player.pause()
                else card.player.play()
            }
        }
    }
}
