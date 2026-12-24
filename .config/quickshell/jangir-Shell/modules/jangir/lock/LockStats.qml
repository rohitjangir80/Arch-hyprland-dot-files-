pragma ComponentBehavior: Bound
import QtQuick

Rectangle {
    id: panel
    required property color accent
    required property color ink
    required property var rows
    required property var samples
    width: 478; height: 242; radius: 30
    color: "transparent"
    component Label: Text {
        color: panel.ink; font.family: "Outfit"; font.pixelSize: 14
        textFormat: Text.PlainText; elide: Text.ElideRight
    }
    Column {
        x: 20; y: 21
        Repeater {
            model: panel.rows
            delegate: Item {
                id: stat
                required property var modelData
                width: 231; height: 52
                Label { y: 8; font.family: "Material Symbols Rounded"; font.pixelSize: 19; color: panel.accent; text: stat.modelData[0] }
                Label { x: 30; text: stat.modelData[1]; font.weight: Font.DemiBold }
                Label {
                    anchors.right: parent.right
                    text: stat.modelData[4] + (stat.modelData[3] < 0 ? "—" : Math.round(stat.modelData[3]*100)+"%")
                }
                Label { x: 30; y: 18; width: 201; font.pixelSize: 12; opacity: 0.72; text: stat.modelData[2] }
                Rectangle {
                    x: 30; y: 37; width: 201; height: 3; radius: 2
                    color: Qt.alpha(panel.ink, 0.15)
                    Rectangle {
                        width: parent.width*Math.min(1,Math.max(0,stat.modelData[3]))
                        height: 3; radius: 2; color: panel.accent
                        Behavior on width { NumberAnimation { duration: 350 } }
                    }
                }
            }
        }
    }
    function amount(n) {
        let i=0
        while (n>=1024 && i<4) { n/=1024; i++ }
        return n.toFixed(i ? 1 : 0)+" "+["B","KiB","MiB","GiB","TiB"][i]
    }
    readonly property var latest: samples[samples.length-1] ?? [0,0,0,0]
    onSamplesChanged: graph.requestPaint()
    onAccentChanged: graph.requestPaint()
    onInkChanged: graph.requestPaint()
    Canvas {
        id: graph
        x: 270; y: 25; width: 184; height: 104
        onPaint: {
            const c = getContext("2d")
            c.clearRect(0,0,width,height)
            let peak=1024
            for (const s of panel.samples) peak=Math.max(peak,s[0],s[1])
            for (let k=0;k<2;k++) {
                const ink=k ? panel.ink : panel.accent
                c.beginPath(); c.moveTo(0,height-2)
                for (let i=0;i<panel.samples.length;i++)
                    c.lineTo(width*(40-panel.samples.length+i)/39,height-2-(height-6)*panel.samples[i][k]/peak)
                c.strokeStyle=ink; c.lineWidth=1.8; c.stroke()
                c.lineTo(width,height); c.lineTo(0,height); c.closePath()
                c.fillStyle=Qt.alpha(ink,0.1); c.fill()
            }
        }
    }
    Column {
        x: 270; y: 137; spacing: 7
        Label { color: panel.accent; text: "↓   "+panel.amount(panel.latest[0])+"/s" }
        Label { text: "↑   "+panel.amount(panel.latest[1])+"/s" }
        Label { font.pixelSize: 12; opacity: 0.7; text: "↓ "+panel.amount(panel.latest[2])+"    ↑ "+panel.amount(panel.latest[3]) }
    }
}
