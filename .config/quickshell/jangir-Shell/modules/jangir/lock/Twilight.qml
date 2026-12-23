pragma ComponentBehavior: Bound
import QtQuick
import Qt5Compat.GraphicalEffects

Rectangle {
    id: sky
    required property url wallpaper
    required property string timeLabel
    required property string dateLabel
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
    readonly property color blue: "#30497e"
    color: "#838797"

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
            GradientStop { position: 0; color: "#c6d5d9e1" }
            GradientStop { position: 0.45; color: "#78ccd0da" }
            GradientStop { position: 1; color: "#95313949" }
        }
    }
    Item {
        anchors.centerIn: parent
        width: sky.width / Math.max(0.01,sky.unit)
        height: 1080
        scale: sky.unit
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 12
            spacing: 18
            LockLabel {
                text: sky.timeLabel.split(" ")[0]
                font.pixelSize: 154
                font.weight: Font.Bold
                color: sky.blue
                styleColor: "#99ffffff"
            }
            LockLabel {
                y: 132
                text: sky.timeLabel.split(" ")[1] || ""
                font.pixelSize: 28
                font.letterSpacing: 3
                color: sky.blue
                styleColor: "#99ffffff"
            }
        }
        LockLabel {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 210
            text: sky.dateLabel.toUpperCase()
            font.pixelSize: 21
            font.letterSpacing: 6
        }
        LockLabel {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 255
            text: sky.weather
            font.pixelSize: 16
        }
        Rectangle {
            anchors.centerIn: parent
            width: 240
            height: width
            radius: width/2
            color: "#8840588e"
            Rectangle {
                anchors.centerIn: parent
                width: 228
                height: width
                radius: width/2
                color: "transparent"
                border.color: "#8840588e"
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
                        color: index ? sky.blue : "#eea092"
                    }
                }
            }
            Rectangle {
                anchors.centerIn: parent
                width: 210
                height: width
                radius: width/2
                color: "#263558"
                border.width: 4
                border.color: sky.blue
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
            y: 679
            text: sky.username
            font.pixelSize: 25
            font.letterSpacing: 3
        }
        Row {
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
                        GradientStop { position: 0; color: sky.blue }
                        GradientStop { position: 1; color: "#e7a599" }
                    }
                }
            }
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 28
            y: 993
            spacing: 14
            LockChart { title: "CPU"; samples: sky.cpu }
            LockChart { title: "GPU"; samples: sky.gpu; tint: "#ffa78f" }
            LockChart { title: "RAM"; samples: sky.ram }
        }
    }
}
