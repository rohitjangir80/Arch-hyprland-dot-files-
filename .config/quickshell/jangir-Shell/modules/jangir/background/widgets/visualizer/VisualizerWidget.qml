import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.jangir.background.widgets

AbstractBackgroundWidget {
    id: root

    configEntryName: "visualizer"

    readonly property string style: DesktopWidgets.visualizerStyle
    readonly property bool useCoverColors: configEntry.colorSource === "cover"
    implicitWidth: screenWidth
    implicitHeight: configEntry.height ?? 260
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
        active: true
        sensitivity: root.configEntry.sensitivity ?? 1
    }

    VisualizerShader {
        anchors.fill: parent
        style: root.style === "mirror" ? "prism-peaks" : root.style
        engine: levelEngine
        color1: root.visualizerColors[0]
        color2: root.visualizerColors[1]
        color3: root.visualizerColors[2]
    }
}
