pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell.Widgets
import qs
import qs.modules.common.widgets

Item {
    id: deck
    required property var eq
    readonly property var player: eq.player
    readonly property color pink: "#f4bdd8"
    readonly property color ink: "#fff2f8"
    readonly property color muted: "#ceb9c8"
    signal advanced()
    function stamp(n) {
        const t = Math.max(0, Math.floor(n || 0))
        return Math.floor(t / 60) + ":" + String(t % 60).padStart(2, "0")
    }
    component LabelLine: Text {
        color: deck.ink
        font.family: "JetBrainsMono Nerd Font"
        font.pixelSize: 13
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }
    component Key: Rectangle {
        id: key
        property string glyph: ""
        property string caption: ""
        property bool chosen: false
        required property string hint
        signal clicked()
        width: 36
        height: 32
        radius: 8
        color: chosen ? deck.pink : mouse.containsMouse ? "#39ffc5e3" : caption ? "#18ffffff" : "transparent"
        Behavior on color { ColorAnimation { duration: 120 } }
        MaterialSymbol {
            anchors.centerIn: parent
            visible: key.glyph !== ""
            text: key.glyph
            iconSize: key.height > 36 ? 34 : 21
            fill: 1
            color: key.chosen ? "#2a1825" : deck.pink
        }
        LabelLine {
            anchors.centerIn: parent
            text: key.caption
            font.pixelSize: 12
            color: key.chosen ? "#2a1825" : deck.ink
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: key.clicked()
        }
        ToolTip.visible: mouse.containsMouse && hint !== ""
        ToolTip.delay: 500
        ToolTip.text: hint
    }
    Rectangle {
        width: 164; height: width; radius: width/2
        anchors.verticalCenter: disc.verticalCenter
        anchors.horizontalCenter: disc.horizontalCenter
        color: "#19ffafd9"
        border.color: "#37ffb9df"
    }
    ClippingRectangle {
        id: disc
        x: 6; y: 5; width: 150; height: width; radius: width/2
        color: "#403040"
        Image {
            anchors.fill: parent
            source: deck.player?.trackArtUrl ?? ""
            sourceSize.width: 384
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            RotationAnimator on rotation {
                from: 0; to: 360; duration: 20000
                loops: Animation.Infinite
                running: true
                paused: !deck.player?.isPlaying || !deck.visible
            }
            MaterialSymbol {
                anchors.centerIn: parent
                visible: parent.status !== Image.Ready
                text: "music_note"; iconSize: 70; color: deck.pink
            }
        }
        Rectangle {
            anchors.fill: parent; radius: width/2; color: "transparent"
            border.width: 3; border.color: deck.pink
        }
        Rectangle {
            anchors.centerIn: parent; width: 21; height: width; radius: 11
            color: "#211820"; border.color: "#71ffffff"
        }
    }
    Item {
        x: 178; width: parent.width-x; height: 164
        LabelLine {
            y: 9; width: parent.width-34
            text: deck.player?.trackTitle || "Nothing playing"
            font.pixelSize: 17; font.bold: true
        }
        Key { anchors.right: parent.right; width: 30; glyph: "close"; hint: "Close"; onClicked: GlobalStates.sidebarLeftOpen = false }
        LabelLine { y: 37; width: parent.width; text: deck.player?.trackArtist || "Start playback in a media app"; color: deck.muted }
        LabelLine { y: 59; width: parent.width; text: deck.player?.identity ?? ""; font.pixelSize: 11; color: deck.pink }
        Slider {
            id: seek
            y: 74; height: 20; width: parent.width; padding: 0
            enabled: !!deck.player?.canSeek && deck.player.length > 0
            value: deck.player?.length > 0 ? deck.player.position / deck.player.length : 0
            onMoved: if (deck.player) deck.player.position = value * deck.player.length
            background: Rectangle {
                y: 8; height: 4; width: seek.width; radius: 2; color: "#32ffffff"
                Rectangle { width: parent.width * seek.position; height: 4; radius: 2; color: deck.pink }
            }
            handle: Rectangle { x: seek.position * (seek.width-10); y: 5; implicitWidth: 10; implicitHeight: 10; radius: 5; color: deck.pink }
        }
        LabelLine { y: 94; text: deck.stamp(deck.player?.position); font.pixelSize: 11; color: deck.muted }
        LabelLine { y: 94; anchors.right: parent.right; text: deck.stamp(deck.player?.length); font.pixelSize: 11; color: deck.muted }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; y: 115; spacing: 14
            Key { y: 5; glyph: "skip_previous"; hint: "Previous"; onClicked: deck.player?.previous() }
            Key { width: 48; height: 42; glyph: deck.player?.isPlaying ? "pause" : "play_arrow"; hint: "Play / pause"; onClicked: deck.player?.togglePlaying() }
            Key { y: 5; glyph: "skip_next"; hint: "Next"; onClicked: deck.player?.next() }
        }
    }
    Rectangle { y: 178; width: parent.width; height: 1; color: "#24ffffff" }
    LabelLine { y: 200; text: "Equalizer"; font.pixelSize: 16; font.bold: true }
    Row {
        y: 194; anchors.right: parent.right; spacing: 8
        LabelLine { y: 8; width: Math.min(implicitWidth, 110); text: deck.eq.presetName; color: deck.pink }
        Key { width: 76; caption: deck.eq.pending ? "Save" : "Saved"; chosen: deck.eq.pending; hint: "Save adjustments"; onClicked: if (deck.eq.pending) deck.eq.saveChanges() }
        Key { glyph: "tune"; hint: "Advanced equalizer"; onClicked: deck.advanced() }
    }
    Item {
        id: graph
        y: 240; width: parent.width; height: 148
        readonly property real step: width / 10
        Rectangle { y: 57; width: parent.width; height: 1; color: "#20ffffff" }
        Canvas {
            id: wave
            width: parent.width; height: 116
            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0,0,width,height)
                const pts = GlobalStates.visualizerPoints
                ctx.beginPath()
                for (let i=0;i<=144;i++) {
                    const a = i/16, k = Math.min(8, Math.floor(a)), f = a-k
                    const db = deck.eq.bands[k]*(1-f)+deck.eq.bands[k+1]*f
                    const amp = pts.length ? Math.min(1, (pts[Math.floor(i*pts.length/145)] || 0)/100) : 0
                    const x = (a+0.5)*graph.step
                    const y = 58-db*4.25 - Math.sin(i*1.81)*amp*9
                    if (i===0) ctx.moveTo(x,y)
                    else ctx.lineTo(x,y)
                }
                ctx.lineJoin="round"
                ctx.strokeStyle="#28ffacd7"; ctx.lineWidth=9; ctx.stroke()
                ctx.strokeStyle="#dcffc6e2"; ctx.lineWidth=2; ctx.stroke()
            }
            Connections { target: deck.eq; function onBandsChanged() { wave.requestPaint() } }
            Connections { target: GlobalStates; function onVisualizerPointsChanged() { if (deck.visible) wave.requestPaint() } }
        }
        Repeater {
            model: 10
            delegate: Item {
                id: band
                required property int index
                x: index * graph.step; width: graph.step; height: 146
                readonly property real gain: Number(deck.eq.bands[index] ?? 0)
                readonly property real center: 58 - gain*4.25
                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 7; width: 6; height: 102; radius: 3; color: "#26ffffff" }
                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: band.center; width: 6; height: 109-y; radius: 3; color: deck.pink }
                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: band.center-height/2; width: drag.containsMouse ? 16 : 12; height: width; radius: width/2; color: deck.pink }
                LabelLine {
                    y: 118; anchors.horizontalCenter: parent.horizontalCenter
                    text: drag.containsMouse ? (band.gain>0 ? "+" : "")+band.gain+"dB" : deck.eq.bandLabels[band.index]
                    font.pixelSize: 11; color: drag.containsMouse ? deck.pink : deck.muted
                }
                MouseArea {
                    id: drag
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    function adjust(n) {
                        const gain = Math.max(-12,Math.min(12,Math.round(n)))
                        if (gain !== band.gain) deck.eq.setBand(band.index,gain)
                    }
                    onPressed: mouse => adjust((58-mouse.y)/4.25)
                    onPositionChanged: mouse => { if (pressed) adjust((58-mouse.y)/4.25) }
                    onWheel: wheel => adjust(band.gain+Math.sign(wheel.angleDelta.y))
                }
            }
        }
    }
    Grid {
        y: 389; width: parent.width; columns: 4; spacing: 6
        Repeater {
            model: Object.keys(deck.eq.presetValues)
            delegate: Key {
                required property string modelData
                width: (deck.width-18)/4; height: 34
                caption: modelData; hint: ""; chosen: deck.eq.presetName === modelData
                onClicked: deck.eq.applyPreset(modelData)
            }
        }
    }
}
