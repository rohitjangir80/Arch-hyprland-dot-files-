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
    property var player: null
    property var rows: []
    property var samples: []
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
            id: spectrum
            readonly property int barCount: 22
            readonly property real pitch: Math.min(24, (charts.x + charts.width * (1 - charts.scale) - x - 24) / barCount)
            spacing: pitch * 0.38
            Repeater {
                model: spectrum.barCount
                Rectangle {
                    required property int index
                    anchors.bottom: parent.bottom
                    width: spectrum.pitch * 0.62
                    radius: width / 2
                    readonly property int bin: Math.floor(index * sky.levels.length / spectrum.barCount)
                    readonly property real level: Math.max(0, Math.min(1, (sky.levels[bin] || 0) / 1000))
                    // Lift quiet passages while preserving headroom for peaks.
                    height: 15 + 49 * Math.pow(level, 0.65)
                    Behavior on height { NumberAnimation { duration: 70; easing.type: Easing.OutQuad } }
                    gradient: Gradient {
                        GradientStop { position: 0; color: sky.accent }
                        GradientStop { position: 1; color: sky.pearl }
                    }
                }
            }
        }
        // Sample the same cropped wallpaper region that sits behind the panel.
        Canvas {
            id: corner
            width: 12; height: 8
            opacity: 0
            property url imageUrl: sky.wallpaper
            onImageUrlChanged: if (imageUrl.toString()) loadImage(imageUrl)
            onImageLoaded: requestPaint()
            property color sample: sky.seed
            readonly property real opposite: ((sample.hslSaturation > 0.10 ? sample.hslHue : sky.hue) + 0.5) % 1
            readonly property real panelScale: charts.scale
            onPanelScaleChanged: requestPaint()
            Connections {
                target: background
                function onStatusChanged() { corner.requestPaint() }
                function onWidthChanged() { corner.requestPaint() }
                function onHeightChanged() { corner.requestPaint() }
            }
            onPaint: {
                if (!isImageLoaded(imageUrl) || background.status !== Image.Ready || !sky.width || !sky.height) return
                const sw = background.sourceSize.width, sh = background.sourceSize.height
                const fit = Math.max(sky.width/sw, sky.height/sh)
                const ratio = sky.unit/fit
                const w = charts.width*charts.scale*ratio, h = charts.height*charts.scale*ratio
                const x = (sw+sky.width/fit)/2 - charts.anchors.rightMargin*ratio - w
                const y = (sh-sky.height/fit)/2 + charts.y*ratio
                const c = getContext("2d")
                c.drawImage(imageUrl,x,y,w,h,0,0,width,height)
                const pixels = c.getImageData(0,0,width,height).data
                let r=0,g=0,b=0
                for (let i=0;i<pixels.length;i+=4) {
                    r+=pixels[i]; g+=pixels[i+1]; b+=pixels[i+2]
                }
                const total=255*width*height
                sample=Qt.rgba(r/total,g/total,b/total,1)
            }
        }
        LockStats {
            id: charts
            anchors.right: parent.right
            anchors.rightMargin: 48
            // The visible lower edge stays above the screen edge even when scaled.
            y: parent.height - 88 - height * scale
            transformOrigin: Item.TopRight
            scale: Math.min(1, (parent.width / 2 - 228) / width)
            accent: Qt.hsla(corner.opposite, 0.8, 0.83 - 0.12*corner.sample.hslLightness, 1)
            ink: Qt.hsla(corner.opposite, 0.38, 0.97, 1)
            rows: sky.rows
            samples: sky.samples
        }
        LockNowPlaying {
            x: 32
            y: parent.width < 1440 ? 365 : 32
            transformOrigin: Item.TopLeft
            scale: Math.min(1, (parent.width / 2 - 172) / width)
            visible: !!sky.player
            player: sky.player
            levels: sky.levels
            accent: sky.accent
            base: sky.base
            ink: sky.pearl
        }
    }
}
