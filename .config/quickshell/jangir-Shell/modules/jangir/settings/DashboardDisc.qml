pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import Quickshell.Widgets
import qs.modules.common
import qs.modules.common.widgets

DashboardCard {
    id: deck
    required property var media
    readonly property var player: media.player
    readonly property color accent: Qt.tint("#ffc4df", Qt.alpha(media.artDominantColor, 0.23))
    readonly property real lengthSec: Math.max(0, player?.length || 0)
    tint: "#201c29"
    function timestamp(v) {
        const n = Math.max(0, Math.floor(v || 0))
        return Math.floor(n / 60) + ":" + String(n % 60).padStart(2, "0")
    }
    Rectangle {
        anchors.fill: parent
        radius: deck.cardRadius
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.tint("#343047", Qt.alpha(deck.media.artDominantColor, 0.46)) }
            GradientStop { position: 1; color: "#191720" }
        }
        border.color: "#32ffffff"
    }
    component Transport: Rectangle {
        id: key
        required property string glyph
        required property string hint
        property bool main: false
        signal invoked()
        width: main ? 44 : 36
        height: width
        radius: width/2
        color: main ? deck.accent : hover.hovered ? "#32ffffff" : "#12ffffff"
        opacity: enabled ? 1 : 0.45
        scale: tap.pressed ? 0.92 : hover.hovered ? 1.08 : 1
        Behavior on scale { NumberAnimation { duration: 155; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 170 } }
        MaterialSymbol {
            anchors.centerIn: parent
            text: key.glyph
            iconSize: key.main ? 27 : 21
            color: key.main ? "#281b2a" : "#fff5fb"
            fill: 1
        }
        HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
        TapHandler { id: tap; onTapped: key.invoked() }
        ToolTip.visible: hover.hovered
        ToolTip.delay: 500
        ToolTip.text: hint
    }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 15
        spacing: 5
        RowLayout {
            Layout.fillWidth: true
            spacing: 7
            MaterialSymbol { text: "album"; fill: 1; iconSize: 18; color: deck.accent }
            StyledText {
                Layout.fillWidth: true
                text: deck.media.playing ? "NOW PLAYING" : deck.player ? "PAUSED" : "MUSIC"
                font.pixelSize: 11; font.weight: Font.DemiBold; font.letterSpacing: 1.5
                color: deck.accent
            }
            StyledText {
                Layout.maximumWidth: deck.width * 0.40
                text: deck.player?.identity ?? ""
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: "#ddcedd"; font.pixelSize: 12
            }
        }
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 68
            Item {
                id: disc
                anchors.centerIn: parent
                width: Math.min(parent.height-4, parent.width-8)
                height: width
                scale: deck.media.playing ? 1 : 0.93
                Behavior on scale { NumberAnimation { duration: 380; easing.type: Easing.OutCubic } }
                Rectangle {
                    anchors.fill: parent
                    radius: width/2
                    color: "#16151d"
                    border.color: "#80ffffff"
                }
                Item {
                    anchors.fill: parent
                    anchors.margins: 2
                    RotationAnimator on rotation {
                        from: 0; to: 360; duration: 18000
                        loops: Animation.Infinite
                        running: true
                        paused: !deck.media.playing || !deck.visible
                    }
                    Canvas {
                        anchors.fill: parent
                        onPaint: {
                            const ctx = getContext("2d")
                            const r = width/2
                            if (r <= 0) return
                            ctx.clearRect(0,0,width,height)
                            const g = ctx.createConicalGradient(r,r,0)
                            const colors = ["#747186","#d3e7ff","#a3f8dc","#fff3bf","#efb8df","#88859e","#494953","#eee8ff","#9ee0fd","#ffe8bd","#bda8e8","#747186"]
                            colors.forEach((c,i) => g.addColorStop(i/(colors.length-1),c))
                            ctx.fillStyle = g
                            ctx.beginPath(); ctx.arc(r,r,r,0,Math.PI*2); ctx.fill()
                            ctx.strokeStyle = "#43000000"; ctx.lineWidth = 0.6
                            for (let a=r-2;a>r*0.7;a-=2) {
                                ctx.beginPath(); ctx.arc(r,r,a,0,Math.PI*2); ctx.stroke()
                            }
                        }
                    }
                    ClippingRectangle {
                        anchors.centerIn: parent
                        width: parent.width * 0.76; height: width; radius: width/2
                        color: "#44384f"
                        MaterialSymbol { anchors.centerIn: parent; text: "music_note"; iconSize: parent.width*0.66; color: deck.accent }
                        Image {
                            anchors.fill: parent
                            source: deck.media.displayedArtFilePath || deck.media.artUrl
                            sourceSize: Qt.size(360,360)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            opacity: status === Image.Ready ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: 280 } }
                        }
                    }
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width*0.17; height: width; radius: width/2
                    border.width: 2; border.color: "#95ffffff"; color: "#bb302c3c"
                    Rectangle { anchors.centerIn: parent; width: parent.width*0.55; height: width; radius: width/2; color: "#171521" }
                }
                TapHandler { onTapped: deck.player?.togglePlaying() }
            }
        }
        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: deck.player?.trackTitle || "Nothing playing"
            textFormat: Text.PlainText; elide: Text.ElideRight
            font.pixelSize: 17; font.weight: Font.DemiBold; color: "#fff7fc"
        }
        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: deck.player?.trackArtist || (deck.player ? deck.player.identity : "Play a track in your music app")
            textFormat: Text.PlainText; elide: Text.ElideRight
            font.pixelSize: 12; color: "#d4c8dc"
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            StyledText { text: deck.timestamp(deck.player?.position); font.pixelSize: 11; color: "#d4c8dc" }
            Slider {
                id: seek
                Layout.fillWidth: true
                implicitHeight: 20
                padding: 0
                enabled: !!deck.player?.canSeek && deck.lengthSec > 0
                value: deck.lengthSec ? deck.player.position / deck.lengthSec : 0
                onMoved: if (deck.player) deck.player.position = value * deck.lengthSec
                background: Rectangle {
                    y: 8; width: seek.width; height: 4; radius: 2; color: "#30ffffff"
                    Rectangle { width: parent.width*seek.position; height: 4; radius: 2; color: deck.accent }
                }
                handle: Rectangle {
                    x: (seek.width-width)*seek.visualPosition; y: 5
                    implicitWidth: 10; implicitHeight: 10; radius: 5; color: deck.accent
                }
            }
            StyledText { text: deck.timestamp(deck.lengthSec); font.pixelSize: 11; color: "#d4c8dc" }
        }
        Row {
            Layout.alignment: Qt.AlignHCenter
            spacing: 15
            Transport { y: 4; glyph: "skip_previous"; hint: "Previous"; enabled: !!deck.player?.canGoPrevious; onInvoked: deck.player?.previous() }
            Transport { main: true; glyph: deck.media.playing ? "pause" : "play_arrow"; hint: deck.media.playing ? "Pause" : "Play"; enabled: !!deck.player; onInvoked: deck.player?.togglePlaying() }
            Transport { y: 4; glyph: "skip_next"; hint: "Next"; enabled: !!deck.player?.canGoNext; onInvoked: deck.player?.next() }
        }
    }
}
