import QtQuick

Rectangle {
    id: sky
    required property url wallpaper
    required property string timeLabel
    required property string dateLabel
    required property bool showLock
    readonly property real unit: Math.min(width / 1500, height / 1000)
    color: "#191728"

    property bool entering: true
    property real progress: entering ? 0 : 1

    NumberAnimation on progress {
        running: sky.entering
        from: 0
        to: 1
        duration: 680
        easing.type: Easing.OutCubic
    }

    Image {
        scale: 1 + (1 - sky.progress) * 0.055
        opacity: sky.progress
        anchors.fill: parent
        source: sky.wallpaper
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: "#88110e26" }
            GradientStop { position: 0.46; color: "#40292454" }
            GradientStop { position: 0.71; color: "#35fe947c" }
            GradientStop { position: 0.8; color: "#18151135" }
            GradientStop { position: 1; color: "#bb0d0b1d" }
        }
    }

    Canvas {
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0,0,width,height)
            const u = sky.unit
            const glow = ctx.createRadialGradient(width*.5,height*.37,0,width*.5,height*.37,height*.37)
            glow.addColorStop(0,"#606e5099")
            glow.addColorStop(1,"#006e5099")
            ctx.fillStyle = glow
            ctx.fillRect(0,0,width,height)
            let seed = 37
            function random() {
                seed = seed * 16807 % 2147483647
                return seed / 2147483647
            }
            ctx.fillStyle = "#ffede0"
            for (let i=0; i<235; ++i) {
                const x = random()*width, y = random()*height*.62
                if (Math.abs(x-width/2)<300*u && y>height*.18) continue
                ctx.globalAlpha = (.22+random()*.75)*(1-y/height)
                const r = (.55+random()*1.25)*u
                ctx.beginPath()
                ctx.arc(x,y,r,0,Math.PI*2)
                ctx.fill()
                if (i%17===0) {
                    ctx.fillRect(x-.5*u,y-5*u,u,10*u)
                    ctx.fillRect(x-4*u,y-.5*u,8*u,u)
                }
            }
            ctx.globalAlpha = 1
        }
    }

    Item {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -sky.height*.13
        scale: sky.unit * (0.92 + sky.progress * 0.08)
        opacity: sky.progress
        transform: Translate { y: (1 - sky.progress) * 36 * sky.unit }

        Text {
            anchors.centerIn: parent
            text: sky.timeLabel
            font.family: "Noto Serif Display"
            font.weight: Font.Light
            font.pixelSize: 170
            font.letterSpacing: -5
            color: "#fff1e5"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 116
            text: sky.dateLabel.toUpperCase()
            font.pixelSize: 17
            font.weight: Font.Medium
            font.letterSpacing: 5
            color: "#ffd5bc"
        }
        Row {
            visible: sky.showLock
            anchors.horizontalCenter: parent.horizontalCenter
            y: -139
            spacing: 18
            Repeater {
                model: 3
                delegate: Item {
                    required property int index
                    width: index === 1 ? 24 : 84
                    height: 28
                    Rectangle {
                        visible: index !== 1
                        anchors.centerIn: parent
                        width: parent.width
                        height: 1
                        color: "#90ffd7ba"
                    }
                    Rectangle {
                        visible: index === 1
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 16
                        height: 20
                        radius: 8
                        color: "transparent"
                        border.width: 2
                        border.color: "#ffdabd"
                        Rectangle {
                            y: 10
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 23
                            height: 17
                            radius: 5
                            color: "#ffdabd"
                            Rectangle {
                                anchors.centerIn: parent
                                width: 3
                                height: 7
                                radius: 2
                                color: "#453553"
                            }
                        }
                    }
                }
            }
        }
    }
}
