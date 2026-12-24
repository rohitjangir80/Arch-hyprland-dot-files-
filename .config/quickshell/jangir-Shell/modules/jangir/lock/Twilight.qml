pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Qt5Compat.GraphicalEffects

Rectangle {
    id: sky
    required property url wallpaper
    required property string timeLabel
    required property date today
    property bool entering: true
    property url avatar
    property string username
    property string weather
    property var levels: []
    property var cpu: []
    property var gpu: []
    property var ram: []
    property real blurRadius: 26
    readonly property real unit: Math.min(width / 850, height / 1080)
    ColorQuantizer {
        id: palette
        source: sky.wallpaper
        depth: 3
        rescaleSize: 64
    }
    readonly property color seed: {
        let best = Qt.rgba(0.55, 0.52, 0.74, 1)
        let score = -1
        for (const sample of palette.colors) {
            const weight = sample.hslSaturation * (1 - Math.abs(sample.hslLightness - 0.5))
            if (weight > score) {
                score = weight
                best = sample
            }
        }
        return best
    }
    readonly property real hue: Math.max(0, seed.hslHue)
    readonly property color accent: Qt.hsla(hue, seed.hslSaturation * 0.65 + 0.2, 0.82, 1)
    readonly property color base: Qt.hsla(hue, seed.hslSaturation * 0.45, 0.09, 1)
    readonly property color pearl: Qt.hsla(hue, 0.4, 0.96, 1)
    color: base
    FontLoader {
        id: weekdayFont
        source: "file://" + Quickshell.env("HOME") + "/.local/share/fonts/VesperCut.ttf"
    }

    Image {
        id: background
        anchors.fill: parent
        source: sky.wallpaper
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }
    FastBlur {
        anchors.fill: parent
        source: background
        radius: sky.blurRadius
        cached: true
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(sky.base, 0.75) }
            GradientStop { position: 0.45; color: Qt.alpha(sky.base, 0.48) }
            GradientStop { position: 1; color: Qt.alpha(sky.base, 0.84) }
        }
    }
    Item {
        anchors.centerIn: parent
        width: sky.width / Math.max(0.01,sky.unit)
        height: 1080
        scale: sky.unit
        RadialGradient {
            anchors.centerIn: parent
            width: 560
            height: width
            horizontalRadius: width / 2
            verticalRadius: height / 2
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha(sky.accent, 0.4) }
                GradientStop { position: 0.46; color: Qt.alpha(sky.accent, 0.16) }
                GradientStop { position: 1; color: Qt.alpha(sky.accent, 0) }
            }
        }
        Column {
            NumberAnimation on opacity {
                from: 0.2
                to: 1
                duration: 520
                easing.type: Easing.OutCubic
            }
            anchors.horizontalCenter: parent.horizontalCenter
            y: 94
            spacing: 12
            LockLabel {
                anchors.horizontalCenter: parent.horizontalCenter
                text: sky.today.toLocaleDateString(Qt.locale("en_US"), "dddd").toUpperCase()
                font.family: weekdayFont.name
                font.weight: Font.Normal
                font.pixelSize: 78
                color: sky.pearl
            }
            LockLabel {
                anchors.horizontalCenter: parent.horizontalCenter
                text: sky.today.toLocaleDateString(Qt.locale("en_US"), "MMMM d, yyyy").toUpperCase()
                font.pixelSize: 21
                font.letterSpacing: 4
                color: sky.accent
            }
            LockLabel {
                anchors.horizontalCenter: parent.horizontalCenter
                text: sky.timeLabel
                font.pixelSize: 32
                font.letterSpacing: 2
                color: sky.pearl
            }
        }
        LockLabel {
            anchors.horizontalCenter: parent.horizontalCenter
            color: sky.accent
            y: 316
            text: sky.weather
            font.pixelSize: 16
        }
        Rectangle {
            anchors.centerIn: parent
            width: 240
            height: width
            radius: width/2
            color: Qt.alpha(sky.accent, 0.16)
            Rectangle {
                anchors.centerIn: parent
                width: 228
                height: width
                radius: width/2
                color: "transparent"
                border.color: Qt.alpha(sky.accent, 0.55)
                rotation: 12
                RotationAnimator on rotation {
                    running: sky.entering
                    from: 12
                    to: 372
                    duration: 36000
                    loops: Animation.Infinite
                }
                Repeater {
                    model: 2
                    Rectangle {
                        required property int index
                        x: index*228-width/2
                        y: 114-height/2
                        width: index ? 11 : 9
                        height: width
                        radius: width/2
                        border.color: "white"
                        border.width: 2
                        color: index ? sky.accent : sky.pearl
                    }
                }
            }
            Rectangle {
                anchors.centerIn: parent
                width: 210
                height: width
                radius: width/2
                color: sky.base
                border.width: 2
                border.color: sky.accent
                LockLabel {
                    anchors.centerIn: parent
                    visible: portrait.status !== Image.Ready
                    text: sky.username.charAt(0).toUpperCase()
                    font.pixelSize: 84
                }
                Image {
                    id: portrait
                    anchors.centerIn: parent
                    width: 198
                    height: width
                    source: sky.avatar
                    clip: true
                    sourceSize: Qt.size(512, 512)
                    fillMode: Image.PreserveAspectCrop
                    layer.enabled: true
                    layer.effect: OpacityMask {
                        maskSource: Rectangle { width: 198; height: 198; radius: 99 }
                    }
                }
            }
        }
        LockLabel {
            anchors.horizontalCenter: parent.horizontalCenter
            color: sky.pearl
            y: 679
            text: sky.username
            font.pixelSize: 25
            font.letterSpacing: 3
        }
        Row {
            opacity: 0.72
            x: 46
            y: 990
            height: 65
            spacing: 11
            Repeater {
                model: 16
                Rectangle {
                    required property int index
                    anchors.bottom: parent.bottom
                    width: 15
                    radius: 8
                    height: 15 + 49*Math.min(1,(sky.levels[Math.floor(index*sky.levels.length/16)] || 0)/1000)
                    Behavior on height { NumberAnimation { duration: 110 } }
                    gradient: Gradient {
                        GradientStop { position: 0; color: sky.accent }
                        GradientStop { position: 1; color: sky.pearl }
                    }
                }
            }
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 28
            opacity: 0.78
            y: 993
            spacing: 14
            LockChart { title: "CPU"; samples: sky.cpu; tint: sky.accent }
            LockChart { title: "GPU"; samples: sky.gpu; tint: sky.pearl }
            LockChart { title: "RAM"; samples: sky.ram; tint: sky.accent }
        }
    }
}
