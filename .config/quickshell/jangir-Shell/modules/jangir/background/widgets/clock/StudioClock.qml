pragma ComponentBehavior: Bound
import QtQuick
import Quickshell

Loader {
    id: face
    required property string style
    required property date now
    required property bool twelveHour
    readonly property string hour: String(twelveHour ? now.getHours() % 12 || 12 : now.getHours()).padStart(2,"0")
    readonly property string minute: Qt.formatTime(now,"mm")
    readonly property string period: twelveHour ? (now.getHours() < 12 ? " AM" : " PM") : ""
    readonly property string stamp: Qt.formatDate(now,"ddd  ·  d MMM").toUpperCase()
    sourceComponent: face.style === "vesper" ? vesper : face.style === "sage" ? sage : face.style === "dusk" ? dusk : flip

    Component {
        id: vesper
        Column {
            FontLoader {
                id: weekdayFont
                source: "file://" + Quickshell.env("HOME") + "/.local/share/fonts/VesperCut.ttf"
            }
            spacing: 7
            opacity: 0
            Component.onCompleted: reveal.start()
            NumberAnimation on opacity {
                id: reveal
                running: false
                from: 0
                to: 1
                duration: 420
                easing.type: Easing.OutCubic
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: face.now.toLocaleDateString(Qt.locale("en_US"), "dddd").toUpperCase()
                font.family: weekdayFont.name
                font.pixelSize: 53
                color: "#eefffaf7"
            }
            Caption {
                text: face.now.toLocaleDateString(Qt.locale("en_US"), "MMMM d, yyyy").toUpperCase()
                font.pixelSize: 20
                font.letterSpacing: 1
                color: "#f1dae6"
            }
            Caption {
                text: face.hour + ":" + face.minute + face.period
                font.pixelSize: 16
                font.letterSpacing: 0.6
                color: "#ddfffaf7"
            }
        }
    }

    component Caption: Text {
        font.family: "Google Sans Flex"
        font.pixelSize: 13
        font.weight: 650
        font.letterSpacing: 2
        color: "#fff2df"
        anchors.horizontalCenter: parent.horizontalCenter
    }

    Component {
        id: sage
        Rectangle {
            implicitWidth: 228; implicitHeight: 228
            radius: 114
            color: "#183831"
            border.color: "#8aab94"
            Rectangle {
                anchors.fill: parent; anchors.margins: 8
                radius: 106; color: "#e1ead3"
            }
            Repeater {
                model: 60
                delegate: Item {
                    required property int index
                    anchors.fill: parent
                    rotation: index * 6
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 16; radius: 2
                        width: index % 5 ? 1 : 4
                        height: index % 5 ? 4 : 11
                        color: index % 5 ? "#7a9481" : "#23463e"
                    }
                }
            }
            Caption { y: 39; color: "#426554"; text: Qt.formatDate(face.now,"ddd").toUpperCase() }
            Caption { y: 151; font.pixelSize: 19; color: "#345546"; text: Qt.formatDate(face.now,"dd") }
            Repeater {
                model: 2
                delegate: Item {
                    required property int index
                    anchors.fill: parent
                    rotation: index ? face.now.getMinutes()*6 : (face.now.getHours()%12)*30 + face.now.getMinutes()/2
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: index ? 5 : 9; height: index ? 89 : 63
                        radius: width/2; y: 124-height
                        color: index ? "#387968" : "#142f2b"
                    }
                }
            }
            Rectangle { anchors.centerIn: parent; width: 14; height: 14; radius: 7; color: "#ffa86e"; border.width: 3; border.color: "#183831" }
        }
    }
    Component {
        id: dusk
        Rectangle {
            implicitWidth: 322; implicitHeight: 178
            radius: 32
            gradient: Gradient {
                GradientStop { position: 0; color: "#30204d" }
                GradientStop { position: 0.52; color: "#b75e86" }
                GradientStop { position: 1; color: "#ffbc82" }
            }
            Canvas {
                anchors.fill: parent
                onPaint: {
                    const c = getContext("2d")
                    c.reset()
                    for (let i=0;i<3;i++) {
                        c.fillStyle=["#ffe1a62a","#ffe1a648","#ffe1a6"][i]
                        c.beginPath(); c.arc(248,107,44-i*7,0,Math.PI*2); c.fill()
                    }
                    for (let i=0;i<3;i++) {
                        c.fillStyle=["#8e496f","#573969","#302548"][i]
                        c.beginPath(); c.moveTo(0,92+i*22)
                        c.bezierCurveTo(85,60+i*42,148,164-i*10,220,115+i*17)
                        c.quadraticCurveTo(285,83+i*32,322,112+i*14)
                        c.lineTo(322,146); c.quadraticCurveTo(322,178,290,178)
                        c.lineTo(32,178); c.quadraticCurveTo(0,178,0,146); c.fill()
                    }
                }
            }
            Text {
                x: 22; y: 8
                text: face.hour+":"+face.minute
                font.family: "Google Sans Flex"; font.pixelSize: 62; font.weight: 650
                color: "#fff3de"
            }
            Text { x: 235; y: 28; text: face.period; font.pixelSize: 15; color: "#ffdbba" }
            Caption { y: 149; text: face.stamp }
        }
    }
    Component {
        id: flip
        Rectangle {
            implicitWidth: 298; implicitHeight: 172
            radius: 24; color: "#18181c"; border.color: "#555158"
            Row {
                x: 12; y: 12; spacing: 8
                Repeater {
                    model: 2
                    delegate: Rectangle {
                        required property int index
                        width: 133; height: 115; radius: 15
                        gradient: Gradient {
                            GradientStop { position: 0; color: "#424149" }
                            GradientStop { position: 0.5; color: "#343339" }
                            GradientStop { position: 0.51; color: "#2b2a30" }
                            GradientStop { position: 1; color: "#38373e" }
                        }
                        Text {
                            anchors.centerIn: parent
                            text: parent.index ? face.minute : face.hour
                            font.family: "Google Sans Flex"; font.pixelSize: 88; font.weight: 750
                            color: parent.index ? "#ffac77" : "#fff1d9"
                        }
                        Rectangle { anchors.centerIn: parent; width: parent.width; height: 3; color: "#19181d" }
                    }
                }
            }
            Caption { y: 140; text: face.stamp + face.period }
        }
    }
}
