pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.modules.common
import qs.modules.common.widgets

DashboardCard {
    id: editor
    readonly property var prefs: Config.options.island
    readonly property color ink: Appearance.colors.colOnLayer1
    readonly property color accent: Appearance.colors.colPrimary
    readonly property color alt: Appearance.colors.colTertiary
    readonly property var points: [prefs.motionX1, prefs.motionY1, prefs.motionX2, prefs.motionY2]
    readonly property string css: "cubic-bezier(" + points.map(v => v.toFixed(2)).join(", ") + ")"
    readonly property var presets: [
        {name:"Linear", p:[0,0,1,1]},
        {name:"Smooth", p:[0.42,0,0.2,1]},
        {name:"Spring", p:[0.22,1.36,0.36,1]},
        {name:"Bounce", p:[0.3,1.6,0.46,1.12]}
    ]
    property real progress: 1
    property int demo: 0
    function replay() { preview.restart() }
    function setCurve(p) {
        prefs.motionX1=p[0]; prefs.motionY1=p[1]
        prefs.motionX2=p[2]; prefs.motionY2=p[3]
        Qt.callLater(replay)
    }
    NumberAnimation {
        id: preview
        target: editor; property: "progress"; from: 0; to: 1
        duration: editor.prefs.motionDuration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: editor.points.concat([1,1])
    }
    component Caption: Text {
        color: editor.ink
        font.pixelSize: 14
        elide: Text.ElideRight
    }
    component Chip: Rectangle {
        id: chip
        property string label
        property bool selected: false
        signal clicked()
        implicitWidth: labelText.implicitWidth + 24
        implicitHeight: 33
        radius: 15
        color: selected ? editor.accent : Qt.alpha(editor.ink,hover.hovered ? 0.15 : 0.065)
        HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
        TapHandler { onTapped: chip.clicked() }
        Caption {
            id: labelText
            anchors.centerIn: parent
            text: chip.label
            font.pixelSize: 13
            font.weight: Font.DemiBold
            color: chip.selected ? Appearance.colors.colOnPrimary : editor.ink
        }
    }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 12
        RowLayout {
            Layout.fillWidth: true
            MaterialSymbol { text: "animation"; iconSize: 23; color: editor.accent }
            Caption { text: "Island animation"; font.pixelSize: 19; font.weight: Font.DemiBold; Layout.fillWidth: true }
            Chip {
                label: "Reset"
                onClicked: {
                    editor.prefs.motionDuration = 170
                    editor.setCurve([1/3,1,2/3,1])
                }
            }
            Chip { label: "Replay"; selected: true; onClicked: editor.replay() }
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 18
            Rectangle {
                id: graph
                Layout.fillHeight: true
                Layout.fillWidth: true
                Layout.preferredWidth: 280
                radius: 18
                color: Qt.alpha(editor.ink,0.047)
                readonly property real dx: width-48
                readonly property real dy: (height-42)/2
                function px(v) { return 24 + v*dx }
                function py(v) { return 21 + (1.6-v)*dy }
                Canvas {
                    id: curve
                    anchors.fill: parent
                    property var pathPoints: editor.points
                    onPathPointsChanged: requestPaint()
                    onWidthChanged: requestPaint()
                    onHeightChanged: requestPaint()
                    onPaint: {
                        const c=getContext("2d")
                        c.clearRect(0,0,width,height)
                        function line(x,y,u,v,color,width) {
                            c.beginPath(); c.moveTo(x,y); c.lineTo(u,v)
                            c.lineWidth=width; c.strokeStyle=color; c.stroke()
                        }
                        const x=graph.px(0), y=graph.py(0), u=graph.px(1), v=graph.py(1)
                        for(let i=0;i<=4;i++) {
                            const xx=graph.px(i/4), yy=graph.py(i/4)
                            line(xx,graph.py(-0.4),xx,graph.py(1.6),Qt.alpha(editor.ink,0.1),1)
                            line(x,yy,u,yy,Qt.alpha(editor.ink,i%4===0?0.25:0.09),1)
                        }
                        line(x,y,u,v,Qt.alpha(editor.ink,0.2),1)
                        const p=pathPoints
                        const a=graph.px(p[0]), b=graph.py(p[1]), d=graph.px(p[2]), e=graph.py(p[3])
                        line(x,y,a,b,editor.accent,1.6); line(u,v,d,e,editor.alt,1.6)
                        c.beginPath(); c.moveTo(x,y); c.bezierCurveTo(a,b,d,e,u,v)
                        c.lineWidth=3; c.strokeStyle=editor.ink; c.stroke()
                    }
                }
                Repeater {
                    model: 2
                    delegate: Rectangle {
                        required property int index
                        x: graph.px(index)-4; y: graph.py(index)-4
                        width: 8; height: 8; radius: 4; color: editor.ink
                    }
                }
                Repeater {
                    model: 2
                    delegate: Rectangle {
                        id: grip
                        required property int index
                        x: graph.px(editor.points[2*index])-width/2
                        y: graph.py(editor.points[2*index+1])-height/2
                        width: 18; height: 18; radius: 9
                        color: index ? editor.alt : editor.accent
                        border.width: 2; border.color: Appearance.colors.colLayer1
                        MouseArea {
                            anchors.fill: parent; anchors.margins: -8
                            preventStealing: true
                            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                            onPositionChanged: mouse => {
                                if (!pressed) return
                                const p=mapToItem(graph,mouse.x,mouse.y)
                                const x=Math.max(0,Math.min(1,Math.round(100*(p.x-24)/graph.dx)/100))
                                const y=Math.max(-0.4,Math.min(1.6,Math.round(100*(1.6-(p.y-21)/graph.dy))/100))
                                if (grip.index) { editor.prefs.motionX2=x; editor.prefs.motionY2=y }
                                else { editor.prefs.motionX1=x; editor.prefs.motionY1=y }
                            }
                            onReleased: editor.replay()
                        }
                    }
                }
            }
            ColumnLayout {
                Layout.preferredWidth: 310
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 9
                GridLayout {
                    columns: 2
                    Layout.fillWidth: true
                    Repeater {
                        model: editor.presets
                        delegate: Chip {
                            required property var modelData
                            Layout.fillWidth: true
                            label: modelData.name
                            selected: editor.points.every((v,i) => Math.abs(v-modelData.p[i])<0.001)
                            onClicked: editor.setCurve(modelData.p)
                        }
                    }
                }
                RowLayout {
                    Caption { text: "Duration"; Layout.fillWidth: true }
                    Caption { text: editor.prefs.motionDuration+" ms"; color: editor.accent }
                }
                StyledSlider {
                    from: 0; to: 1500; stepSize: 10
                    configuration: StyledSlider.Configuration.XS
                    stopIndicatorValues: [170,500,1000]
                    value: editor.prefs.motionDuration
                    tooltipContent: Math.round(value)+" ms"
                    onMoved: editor.prefs.motionDuration=Math.round(value)
                    onPressedChanged: if (!pressed) editor.replay()
                }
                Caption { text: "Preview effect"; color: Appearance.colors.colSubtext; font.pixelSize: 12 }
                RowLayout {
                    Repeater {
                        model: ["Position","Width","Opacity"]
                        delegate: Chip {
                            required property string modelData
                            required property int index
                            Layout.fillWidth: true
                            label: modelData; selected: editor.demo===index
                            onClicked: { editor.demo=index; editor.replay() }
                        }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    Layout.minimumHeight: 32
                    radius: 14; color: Qt.alpha(editor.ink,0.06); clip: true
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: editor.demo===1 ? parent.width*(0.2+editor.progress*0.54) : 34
                        x: editor.demo===0 ? (parent.width-width)*(0.16+0.64*editor.progress) : (parent.width-width)/2
                        opacity: editor.demo===2 ? Math.max(0,Math.min(1,editor.progress)) : 1
                        height: 22; radius: 11; color: editor.accent
                    }
                    TapHandler { onTapped: editor.replay() }
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Caption { text: editor.css; font.family: "monospace"; color: editor.accent; Layout.fillWidth: true }
            Chip {
                label: copied.running ? "Copied" : "Copy CSS"
                onClicked: { Quickshell.clipboardText=editor.css; copied.restart() }
                Timer { id: copied; interval: 1200 }
            }
        }
    }
}
