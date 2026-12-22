import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

AbstractBackgroundWidget {
    id: root

    configEntryName: "visualizer"

    readonly property string style: DesktopWidgets.visualizerStyle
    readonly property bool shaderStyle: style !== "bars"
    readonly property bool useCoverColors: configEntry.colorSource === "cover"
    implicitWidth: screenWidth
    implicitHeight: shaderStyle ? (configEntry.height ?? 260) : 240
    x: 0
    y: screenHeight - implicitHeight
    draggable: false
    hoverEnabled: false

    function restoreXYBinding() {
        root.x = 0
        root.y = Qt.binding(() => root.screenHeight - root.implicitHeight)
        root.z = Qt.binding(() => root.targetZ)
    }

    readonly property var themePalette: [Appearance.m3colors.m3primary, Appearance.m3colors.m3primaryContainer, Appearance.m3colors.m3tertiary]
    readonly property var coverPalette: {
        // The most saturated cover colors, lifted so they read on any wallpaper
        const colors = Array.from(coverQuantizer.colors).sort((a, b) => b.hslSaturation - a.hslSaturation);
        if (colors.length < 3) return null;
        const lifted = colors.map(c => Qt.hsla(Math.max(c.hslHue, 0), Math.max(c.hslSaturation, 0.45), Math.min(Math.max(c.hslLightness, 0.62), 0.85), 1));
        return lifted.slice(0, 3);
    }
    readonly property bool auroraColors: configEntry.colorSource === "aurora"
    readonly property var visualizerColors: {
        if (auroraColors) {
            const drift = 0.035 * Math.sin(levelEngine.time * 0.36)
            const pulse = Math.max(0, Math.min(1, levelEngine.bass))
            return [
                Qt.hsva(0.43 + drift, 0.76, 0.88 + 0.12 * pulse, 1),
                Qt.hsva(0.56 - drift * 0.65, 0.74, 0.92 + 0.08 * pulse, 1),
                Qt.hsva(0.76 + drift, 0.56 - 0.22 * pulse, 1, 1)
            ]
        }
        if (useCoverColors && coverPalette) return coverPalette
        if (wallPalette) return [wallPalette.primary, wallPalette.third, wallPalette.secondary]
        if (auroraStyle) return [Qt.color("#65ebd6"), Qt.color("#809bff"), Qt.color("#ee9cff")]
        return themePalette
    }

    // Cover art of the current track, cached like the media widget does
    readonly property MprisPlayer activePlayer: MprisController.activePlayer
    readonly property string artUrl: activePlayer?.trackArtUrl ?? ""
    readonly property bool needsCover: useCoverColors
    readonly property string artFilePath: `${Directories.coverArt}/${Qt.md5(artUrl)}`
    property bool coverDownloaded: false
    readonly property string coverUrl: {
        if (!root.needsCover || root.artUrl.length === 0) return "";
        if (root.artUrl.startsWith("file://")) return root.artUrl;
        return root.coverDownloaded ? Qt.resolvedUrl(root.artFilePath) : "";
    }

    onArtFilePathChanged: fetchCover()
    onNeedsCoverChanged: fetchCover()
    function fetchCover() {
        root.coverDownloaded = false;
        if (!root.needsCover || root.artUrl.length === 0 || root.artUrl.startsWith("file://")) return;
        coverDownloader.command = ["bash", "-c", '[ -f "$1" ] || curl -sSL "$2" -o "$1"', "_", root.artFilePath, root.artUrl];
        coverDownloader.running = true;
    }
    Process {
        id: coverDownloader
        onExited: root.coverDownloaded = true
    }
    ColorQuantizer {
        id: coverQuantizer
        source: root.useCoverColors ? root.coverUrl : ""
        depth: 2
        rescaleSize: 64
    }

    VisualizerEngine {
        id: levelEngine
        active: root.shaderStyle
        sensitivity: root.configEntry.sensitivity ?? 1
    }

    Loader {
        anchors.fill: parent
        active: root.style === "bars"
        sourceComponent: BarsVisualizer {}
    }

    Loader {
        anchors.fill: parent
        active: root.shaderStyle
        sourceComponent: VisualizerShader {
            anchors.fill: parent
            style: root.style === "mirror" ? "prism-peaks" : root.style
            engine: levelEngine
            color1: root.visualizerColors[0]
            color2: root.visualizerColors[1]
            color3: root.visualizerColors[2]
        }
    }

    // Original visualizer: one rounded Rectangle per 12 px of screen width
    component BarsVisualizer: Item {
        id: bars

        readonly property list<real> points: GlobalStates.visualizerPoints

        property real barWidth: 4
        property real barSpacing: 8
        property real maxBarHeight: 220
        property real maxVisualizerValue: 1000
        property real smoothingDuration: 150

        readonly property int barCount: Math.max(1, Math.floor(root.screenWidth / (barWidth + barSpacing)))

        readonly property var smoothedPoints: {
            let raw = points
            if (!raw || raw.length === 0) return Array(barCount).fill(0)
            let count = barCount
            let mapped = new Array(count)
            let rawLenM1 = raw.length - 1

            for (let i = 0; i < count; i++) {
                let progress = i / (count - 1 || 1)
                let relPos = progress * rawLenM1
                let low = Math.floor(relPos)
                let high = Math.ceil(relPos)
                let mix = relPos - low
                mapped[i] = (raw[low] * (1 - mix)) + (raw[high] * (high < raw.length ? mix : 0))
            }

            let smoothed = new Array(count)
            let sW = 0.2
            for (let j = 0; j < count; j++) {
                let p = mapped[Math.max(0, j - 1)]
                let n = mapped[Math.min(count - 1, j + 1)]
                smoothed[j] = (p * sW) + (mapped[j] * (1.0 - 2 * sW)) + (n * sW)
            }
            return smoothed
        }

        property real activityOpacity: 0
        Behavior on activityOpacity {
            NumberAnimation { duration: 500; easing.type: Easing.OutCubic }
        }

        Timer {
            id: silenceTimer
            interval: 1000
            onTriggered: bars.activityOpacity = 0
        }

        onPointsChanged: {
            if (points.some(p => p > 0)) {
                bars.activityOpacity = 1.0
                silenceTimer.restart()
            }
        }

        Row {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: bars.barSpacing
            opacity: bars.activityOpacity

            Behavior on opacity {
                NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
            }

            Repeater {
                model: bars.barCount
                Rectangle {
                    required property int index
                    width: bars.barWidth
                    property real pointValue: {
                        const v = bars.smoothedPoints[index] ?? 0
                        return Math.max(bars.barWidth, (v / bars.maxVisualizerValue) * bars.maxBarHeight)
                    }
                    height: pointValue
                    topLeftRadius: bars.barWidth / 2
                    topRightRadius: bars.barWidth / 2
                    anchors.bottom: parent.bottom

                    property real intensity: pointValue / bars.maxBarHeight
                    color: {
                        const t = index / Math.max(1, bars.barCount - 1)
                        const colors = root.visualizerColors
                        const base = t < 0.5 ? colors[0] : colors[1]
                        const next = t < 0.5 ? colors[1] : colors[2]
                        const blend = t < 0.5 ? t * 2 : t * 2 - 1
                        const glow = 0.24 * Math.min(1, intensity)
                        return Qt.rgba(
                            (base.r + (next.r - base.r) * blend) * (1 - glow) + glow,
                            (base.g + (next.g - base.g) * blend) * (1 - glow) + glow,
                            (base.b + (next.b - base.b) * blend) * (1 - glow) + glow, 1)
                    }

                    Behavior on height {
                        NumberAnimation { duration: bars.smoothingDuration; easing.type: Easing.OutQuad }
                    }
                }
            }
        }
    }
}
