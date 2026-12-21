import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import qs
import qs.services
import Qt5Compat.GraphicalEffects
import qs.modules.common
import qs.modules.common.models
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.common.widgets.widgetCanvas
import qs.modules.ii.background.widgets

AbstractBackgroundWidget {
    id: root

    signal requestReset()

    configEntryName: "media"
    hoverEnabled: true

    readonly property var playerList: MprisController.players
    property MprisPlayer currentPlayer: MprisController.activePlayer
    property var artUrl: currentPlayer?.trackArtUrl ?? ""
    property string artDownloadLocation: Directories.coverArt
    property string artFileName: Qt.md5(artUrl)
    property string artFilePath: `${artDownloadLocation}/${artFileName}`

    property real buttonSize: 34
    property real buttonIconSize: 18

    readonly property real mediaProgress: {
        const pos = root.currentPlayer?.position ?? 0
        const len = root.currentPlayer?.length ?? 0
        return len > 0 ? Math.max(0, Math.min(1, pos / len)) : 0
    }

    readonly property real cardSpacing: 12
    readonly property real singleWidth: 132
    readonly property real cardHeight: 120
    readonly property real doubleCardHeight: root.cardHeight * 2 + root.cardSpacing

    readonly property real snapWidth1: root.singleWidth
    readonly property real snapWidth2: root.singleWidth * 2 + root.cardSpacing
    readonly property real snapWidth3: root.singleWidth * 3 + root.cardSpacing * 2

    property string sizeMode: root.configEntry.sizeMode ?? "1x3"

    property real widgetWidth: {
        switch (root.sizeMode) {
            case "1x1": return root.snapWidth1
            case "1x2": return root.snapWidth2
            case "2x2": return root.snapWidth2
            case "2x3": return root.snapWidth3
            default:    return root.snapWidth3
        }
    }

    function modeForWidth(value) {
        var mid1 = (root.snapWidth1 + root.snapWidth2) / 2
        var mid2 = (root.snapWidth2 + root.snapWidth3) / 2
        if (value < mid1) return "1x1"
        if (value < mid2) return "1x2"
        return "1x3"
    }

    readonly property real heightEnterFraction: 0.2
    readonly property real heightEnterDelta: (root.doubleCardHeight - root.cardHeight) * root.heightEnterFraction

    function modeForDrag(dx, dy, startWidth) {
        if (dy > root.heightEnterDelta) {
            if (root.sizeMode === "1x3" || root.sizeMode === "2x3") return "2x3"
            if (root.sizeMode === "1x2" || root.sizeMode === "2x2") return "2x2"
        }
        return root.modeForWidth(startWidth + dx)
    }

    Behavior on widgetWidth {
        animation: Appearance.animation.elementResize.numberAnimation.createObject(this)
    }

    property bool downloaded: false
    property bool showLyrics: false

    property string displayedArtFilePath: {
        if (!root.artUrl || root.artUrl.length === 0) return ""
        if (root.artUrl.startsWith("data:")) return root.artUrl
        if (root.artUrl.startsWith("file:/")) return root.artUrl
        if (root.artUrl.startsWith("/")) return "file://" + root.artUrl
        if (!root.downloaded) return ""
        return Qt.resolvedUrl(artFilePath)
    }

    implicitHeight: card.implicitHeight
    implicitWidth: card.implicitWidth

    onArtFilePathChanged: updateArt()

    function updateArt() {
        if (!root.artUrl || root.artUrl.length === 0) {
            root.downloaded = false
            return
        }
        if (root.artUrl.startsWith("data:") || root.artUrl.startsWith("file:/") || root.artUrl.startsWith("/")) {
            root.downloaded = true
            return
        }
        if (root.artUrl.startsWith("http://") || root.artUrl.startsWith("https://")) {
            coverArtDownloader.targetFile = root.artUrl
            coverArtDownloader.artFilePath = root.artFilePath
            root.downloaded = false
            coverArtDownloader.running = true
        } else {
            root.downloaded = true
        }
    }

    Process {
        id: coverArtDownloader
        property string targetFile: root.artUrl ?? ""
        property string artFilePath: root.artFilePath
        command: ["bash", "-c", `[ -f ${artFilePath} ] || curl -sSL '${targetFile}' -o '${artFilePath}'`]
        onExited: { root.downloaded = true }
    }

    StyledRectangularShadow {
        target: card
        z: -2
        visible: Config.options.background.widgets.shadow
    }

    WidgetCard {
        id: card
        auroraAccent: "#ac94ff"
        widget: root
        shadowed: false
        implicitWidth: root.widgetWidth
        implicitHeight: (root.sizeMode === "2x3" || root.sizeMode === "2x2")
            ? root.doubleCardHeight
            : (root.cardHeight + (root.sizeMode === "1x3" && root.showLyrics ? 264 : 0))
        clip: true

        Behavior on implicitHeight {
            NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
        }

        Loader {
            anchors.fill: parent
            sourceComponent: {
                if (root.sizeMode === "1x1") return oneByOneContent
                if (root.sizeMode === "1x2") return oneByTwoContent
                if (root.sizeMode === "2x2") return twoByTwoContent
                if (root.sizeMode === "2x3") return twoByThreeContent
                return oneByThreeContent
            }
        }

        // 1x1
        Component {
            id: oneByOneContent
            Item {
                id: squareArt
                anchors.fill: parent
                layer.enabled: true
                layer.effect: OpacityMask {
                    maskSource: Rectangle {
                        width: squareArt.width
                        height: squareArt.height
                        radius: card.radius
                    }
                }

                StyledImage {
                    anchors.fill: parent
                    source: root.displayedArtFilePath
                    fillMode: Image.PreserveAspectCrop
                    cache: false
                    antialiasing: true
                    sourceSize.width: root.singleWidth * 2
                    sourceSize.height: root.cardHeight * 2
                    visible: root.displayedArtFilePath !== ""
                }

                MaterialSymbol {
                    anchors.centerIn: parent
                    fill: 1
                    text: "music_note"
                    iconSize: root.cardHeight / 3
                    color: Appearance.colors.colOnSecondaryContainer
                    visible: root.displayedArtFilePath === ""
                }

                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "transparent" }
                        GradientStop { position: 0.5; color: ColorUtils.transparentize("#000000", 0.85) }
                        GradientStop { position: 1.0; color: ColorUtils.transparentize("#000000", 0.1) }
                    }
                }

                RowLayout {
                    anchors {
                        bottom: parent.bottom
                        horizontalCenter: parent.horizontalCenter
                        bottomMargin: 10
                    }
                    spacing: 4
                    visible: MprisController.activePlayer !== null

                    RippleButton {
                        implicitWidth: 26
                        implicitHeight: 26
                        buttonRadius: Appearance.rounding?.full ?? 999
                        colBackground: "transparent"
                        colBackgroundHover: ColorUtils.transparentize("#ffffff", 0.8)
                        colRipple: ColorUtils.transparentize("#ffffff", 0.7)
                        downAction: () => root.currentPlayer?.previous()

                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: "skip_previous"
                            iconSize: 16
                            fill: 1
                            color: Appearance.colors.colPrimary
                        }
                    }

                    MaterialShapeWrappedMaterialSymbol {
                        shape: MaterialShape.Shape.Cookie12Sided
                        color: Appearance.colors.colPrimary
                        colSymbol: Appearance.colors.colOnPrimary
                        text: root.currentPlayer?.isPlaying ? "pause" : "play_arrow"
                        iconSize: 18
                        fill: 1
                        padding: 6

                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.currentPlayer?.togglePlaying()
                        }
                    }

                    RippleButton {
                        implicitWidth: 26
                        implicitHeight: 26
                        buttonRadius: Appearance.rounding?.full ?? 999
                        colBackground: "transparent"
                        colBackgroundHover: ColorUtils.transparentize("#ffffff", 0.8)
                        colRipple: ColorUtils.transparentize("#ffffff", 0.7)
                        downAction: () => root.currentPlayer?.next()

                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: "skip_next"
                            iconSize: 16
                            fill: 1
                            color: Appearance.colors.colPrimary
                        }
                    }
                }
            }
        }

        // 1x2
        Component {
            id: oneByTwoContent
            RowLayout {
                anchors.fill: parent
                spacing: 0

                Rectangle {
                    id: artBlock
                    Layout.fillHeight: true
                    Layout.preferredWidth: root.cardHeight
                    color: Appearance.colors.colSurfaceContainerLow
                    topLeftRadius: root.auroraStyle ? 16 : card.radius
                    bottomLeftRadius: root.auroraStyle ? 16 : card.radius
                    topRightRadius: root.auroraStyle ? 16 : 0
                    bottomRightRadius: root.auroraStyle ? 16 : 0
                    clip: true
                    layer.enabled: true
                    layer.effect: OpacityMask {
                        maskSource: Rectangle {
                            width: artBlock.width
                            height: artBlock.height
                            topLeftRadius: root.auroraStyle ? 16 : card.radius
                            bottomLeftRadius: root.auroraStyle ? 16 : card.radius
                            topRightRadius: root.auroraStyle ? 16 : 0
                            bottomRightRadius: root.auroraStyle ? 16 : 0
                        }
                    }

                    StyledImage {
                        anchors.fill: parent
                        source: root.displayedArtFilePath
                        fillMode: Image.PreserveAspectCrop
                        cache: false
                        antialiasing: true
                        sourceSize.width: artBlock.width * 2
                        sourceSize.height: artBlock.height * 2
                        visible: root.displayedArtFilePath !== ""
                    }

                    MaterialSymbol {
                        anchors.centerIn: parent
                        fill: 1
                        text: "music_note"
                        iconSize: root.cardHeight / 3
                        color: Appearance.colors.colOnSecondaryContainer
                        visible: root.displayedArtFilePath === ""
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.leftMargin: 14
                    Layout.rightMargin: 12
                    Layout.topMargin: 12
                    Layout.bottomMargin: 10
                    spacing: 4

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        StyledText {
                            Layout.fillWidth: true
                            text: root.currentPlayer?.trackArtist ?? "Play"
                            font.pixelSize: Appearance.font.pixelSize.small
                            font.weight: Font.DemiBold
                            color: Appearance.colors.colOnPrimaryContainer
                            elide: Text.ElideRight
                        }
                        StyledText {
                            Layout.fillWidth: true
                            text: root.currentPlayer?.trackTitle ?? Translation.tr("Something")
                            font.pixelSize: Appearance.font.pixelSize.smaller
                            color: Appearance.colors.colOnPrimaryContainer
                            opacity: 0.6
                            elide: Text.ElideRight
                        }
                    }

                    Item { Layout.fillHeight: true }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 4

                        RippleButton {
                            implicitWidth: 28
                            implicitHeight: 28
                            buttonRadius: Appearance.rounding?.full ?? 999
                            colBackground: "transparent"
                            colBackgroundHover: Appearance.colors.colPrimaryContainerHover
                            colRipple: Appearance.colors.colPrimaryContainerActive
                            downAction: () => root.currentPlayer?.previous()

                            MaterialSymbol {
                                anchors.centerIn: parent
                                text: "skip_previous"
                                iconSize: root.buttonIconSize - 2
                                fill: 1
                                color: Appearance.colors.colOnPrimaryContainer
                            }
                        }

                        MaterialShapeWrappedMaterialSymbol {
                            shape: MaterialShape.Shape.Cookie12Sided
                            color: Appearance.colors.colPrimary
                            colSymbol: Appearance.colors.colOnPrimary
                            text: root.currentPlayer?.isPlaying ? "pause" : "play_arrow"
                            iconSize: root.buttonIconSize + 4
                            fill: 1
                            padding: 7

                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.currentPlayer?.togglePlaying()
                            }
                        }

                        RippleButton {
                            implicitWidth: 28
                            implicitHeight: 28
                            buttonRadius: Appearance.rounding?.full ?? 999
                            colBackground: "transparent"
                            colBackgroundHover: Appearance.colors.colPrimaryContainerHover
                            colRipple: Appearance.colors.colPrimaryContainerActive
                            downAction: () => root.currentPlayer?.next()

                            MaterialSymbol {
                                anchors.centerIn: parent
                                text: "skip_next"
                                iconSize: root.buttonIconSize - 2
                                fill: 1
                                color: Appearance.colors.colOnPrimaryContainer
                            }
                        }
                    }
                }
            }
        }

        // 2x2
        Component {
            id: twoByTwoContent
            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                // Art 
                Rectangle {
                    id: bigArt
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: Appearance.colors.colSurfaceContainerLow
                    topLeftRadius: root.auroraStyle ? 16 : card.radius
                    topRightRadius: card.radius
                    bottomLeftRadius: 0
                    bottomRightRadius: root.auroraStyle ? 16 : 0
                    clip: true
                    layer.enabled: true
                    layer.effect: OpacityMask {
                        maskSource: Rectangle {
                            width: bigArt.width
                            height: bigArt.height
                            topLeftRadius: root.auroraStyle ? 16 : card.radius
                            topRightRadius: card.radius
                            bottomLeftRadius: 0
                            bottomRightRadius: root.auroraStyle ? 16 : 0
                        }
                    }

                    StyledImage {
                        anchors.fill: parent
                        source: root.displayedArtFilePath
                        fillMode: Image.PreserveAspectCrop
                        cache: false
                        antialiasing: true
                        sourceSize.width: bigArt.width * 2
                        sourceSize.height: bigArt.height * 2
                        visible: root.displayedArtFilePath !== ""
                    }

                    MaterialSymbol {
                        anchors.centerIn: parent
                        fill: 1
                        text: "music_note"
                        iconSize: root.cardHeight / 2.5
                        color: Appearance.colors.colOnSecondaryContainer
                        visible: root.displayedArtFilePath === ""
                    }
                }

                // Artist / title
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 14
                    Layout.rightMargin: 14
                    Layout.topMargin: 10
                    spacing: 2

                    StyledText {
                        Layout.fillWidth: true
                        text: root.currentPlayer?.trackArtist ?? "Play"
                        font.pixelSize: Appearance.font.pixelSize.normal
                        font.weight: Font.DemiBold
                        color: Appearance.colors.colOnPrimaryContainer
                        elide: Text.ElideRight
                    }
                    StyledText {
                        Layout.fillWidth: true
                        text: root.currentPlayer?.trackTitle ?? Translation.tr("Something")
                        font.pixelSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colOnPrimaryContainer
                        opacity: 0.65
                        elide: Text.ElideRight
                    }
                }

                // Controls
                RowLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 8
                    Layout.bottomMargin: 12
                    spacing: 6

                    RippleButton {
                        implicitWidth: 28
                        implicitHeight: 28
                        buttonRadius: Appearance.rounding?.full ?? 999
                        colBackground: "transparent"
                        colBackgroundHover: Appearance.colors.colPrimaryContainerHover
                        colRipple: Appearance.colors.colPrimaryContainerActive
                        downAction: () => root.currentPlayer?.previous()

                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: "skip_previous"
                            iconSize: root.buttonIconSize - 2
                            fill: 1
                            color: Appearance.colors.colOnPrimaryContainer
                        }
                    }

                    MaterialShapeWrappedMaterialSymbol {
                        shape: MaterialShape.Shape.Cookie12Sided
                        color: Appearance.colors.colPrimary
                        colSymbol: Appearance.colors.colOnPrimary
                        text: root.currentPlayer?.isPlaying ? "pause" : "play_arrow"
                        iconSize: root.buttonIconSize + 6
                        fill: 1
                        padding: 8

                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.currentPlayer?.togglePlaying()
                        }
                    }

                    RippleButton {
                        implicitWidth: 28
                        implicitHeight: 28
                        buttonRadius: Appearance.rounding?.full ?? 999
                        colBackground: "transparent"
                        colBackgroundHover: Appearance.colors.colPrimaryContainerHover
                        colRipple: Appearance.colors.colPrimaryContainerActive
                        downAction: () => root.currentPlayer?.next()

                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: "skip_next"
                            iconSize: root.buttonIconSize - 2
                            fill: 1
                            color: Appearance.colors.colOnPrimaryContainer
                        }
                    }
                }
            }
        }

        // 1x3
        Component {
            id: oneByThreeContent
            Column {
                anchors.fill: parent
                spacing: 0

                // Main Row
                Item {
                    width: parent.width
                    height: root.cardHeight

                    Item {
                        id: artRect
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        width: 102
                        height: width

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: -3
                            radius: width / 2
                            color: Qt.alpha(Appearance.m3colors.m3primary, 0.18)
                            border.color: Qt.alpha(Appearance.m3colors.m3primary, 0.34)
                        }
                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: "#13151d"
                        }
                        // The foil reflects a fixed light source as the printed face spins.
                        ConicalGradient {
                            anchors.fill: parent
                            anchors.margins: 1
                            cached: true
                            source: Rectangle { width: 100; height: 100; radius: 50 }
                            gradient: Gradient {
                                GradientStop { position: 0; color: "#53576a" }
                                GradientStop { position: 0.10; color: "#f8fcff" }
                                GradientStop { position: 0.17; color: "#93dfef" }
                                GradientStop { position: 0.23; color: "#9683b2" }
                                GradientStop { position: 0.34; color: "#424859" }
                                GradientStop { position: 0.45; color: "#f9e2bc" }
                                GradientStop { position: 0.51; color: "#acb5c6" }
                                GradientStop { position: 0.64; color: "#535969" }
                                GradientStop { position: 0.76; color: "#ccacf0" }
                                GradientStop { position: 0.82; color: "#fffefe" }
                                GradientStop { position: 0.90; color: "#a8dbe0" }
                                GradientStop { position: 1; color: "#53576a" }
                            }
                        }
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 5
                            radius: width / 2
                            color: "#191b23"
                            border.color: "#bcffffff"
                        }
                        Image {
                            id: discArt
                            anchors.centerIn: parent
                            width: 88
                            height: width
                            fillMode: Image.PreserveAspectCrop
                            source: root.displayedArtFilePath
                            sourceSize: Qt.size(256, 256)
                            asynchronous: true
                            smooth: true
                            layer.enabled: true
                            layer.smooth: true
                            layer.effect: OpacityMask {
                                maskSource: Rectangle { width: discArt.width; height: width; radius: width / 2 }
                            }
                            NumberAnimation on rotation {
                                from: 0
                                to: 360
                                duration: 16000
                                loops: Animation.Infinite
                                running: discArt.status === Image.Ready && discArt.visible
                                paused: running && !(root.currentPlayer?.isPlaying ?? false)
                            }
                        }
                        Rectangle {
                            anchors.centerIn: parent
                            visible: discArt.status === Image.Ready
                            width: 20
                            height: width
                            radius: width / 2
                            color: "#b5222430"
                            border.color: "#adffffff"
                            Rectangle {
                                anchors.centerIn: parent
                                width: 10
                                height: width
                                radius: width / 2
                                color: Appearance.m3colors.m3surface
                                border.color: "#c1d2db"
                            }
                        }
                        MaterialSymbol {
                            anchors.centerIn: parent
                            visible: discArt.status !== Image.Ready
                            text: "music_note"
                            iconSize: 36
                            color: "#d7dbea"
                        }
                    }

                    ColumnLayout {
                        anchors {
                            left: artRect.right
                            right: parent.right
                            top: parent.top
                            bottom: parent.bottom
                            leftMargin: 16
                            rightMargin: 14
                        }
                        spacing: 0

                        // Title + artist
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 2

                            StyledText {
                                Layout.fillWidth: true
                                text: root.currentPlayer?.trackTitle || Translation.tr("Music")
                                font.pixelSize: 17
                                font.weight: Font.DemiBold
                                color: Appearance.colors.colOnPrimaryContainer
                                elide: Text.ElideRight
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: root.currentPlayer?.trackArtist || ""
                                font.pixelSize: Appearance.font.pixelSize.small
                                color: Appearance.colors.colOnPrimaryContainer
                                opacity: 0.65
                                elide: Text.ElideRight
                            }
                        }

                        // Controls 
                        Rectangle {
                            id: controlsPill
                            Layout.bottomMargin: 6
                            Layout.alignment: Qt.AlignRight
                            implicitWidth: controlsRow.implicitWidth + 10
                            implicitHeight: root.buttonSize + 8
                            radius: Appearance.rounding?.full ?? 999
                            color: ColorUtils.transparentize(Appearance.colors.colOnPrimaryContainer, 0.9)

                            RowLayout {
                                id: controlsRow
                                anchors.centerIn: parent
                                spacing: 2
                        
                                RippleButton {
                                    implicitWidth: root.buttonSize
                                    implicitHeight: root.buttonSize
                                    buttonRadius: Appearance.rounding?.full ?? 999
                                    colBackground: root.showLyrics
                                        ? Appearance.colors.colPrimary
                                        : "transparent"
                                    colBackgroundHover: Appearance.colors.colPrimaryContainerHover
                                    colRipple: Appearance.colors.colPrimaryContainerActive
                                    downAction: () => { root.showLyrics = !root.showLyrics }

                                    MaterialSymbol {
                                        anchors.centerIn: parent
                                        text: "lyrics"
                                        iconSize: root.buttonIconSize
                                        fill: root.showLyrics ? 1 : 0
                                        color: root.showLyrics
                                            ? Appearance.colors.colOnPrimary
                                            : Appearance.colors.colOnPrimaryContainer
                                    }
                                }

                                MaterialShapeWrappedMaterialSymbol {
                                    shape: MaterialShape.Shape.Cookie12Sided
                                    color: Appearance.colors.colPrimary
                                    colSymbol: Appearance.colors.colOnPrimary
                                    text: root.currentPlayer?.isPlaying ? "pause" : "play_arrow"
                                    iconSize: root.buttonIconSize + 12
                                    fill: 1
                                    padding: 8

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: root.currentPlayer?.togglePlaying()
                                    }
                                }

                                RippleButton {
                                    implicitWidth: root.buttonSize
                                    implicitHeight: root.buttonSize
                                    buttonRadius: Appearance.rounding?.full ?? 999
                                    colBackground: "transparent"
                                    colBackgroundHover: Appearance.colors.colPrimaryContainerHover
                                    colRipple: Appearance.colors.colPrimaryContainerActive
                                    downAction: () => root.currentPlayer?.next()
                                    altAction: () => root.currentPlayer?.previous()

                                    MaterialSymbol {
                                        anchors.centerIn: parent
                                        text: "skip_next"
                                        iconSize: root.buttonIconSize
                                        fill: 1
                                        color: Appearance.colors.colOnPrimaryContainer
                                    }
                                }
                            }
                        }
                    }
                }

                // Divisor
                Item {
                    width: parent.width
                    height: root.showLyrics ? 2 : 0
                    visible: root.showLyrics

                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width - 48
                        height: 1
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: "transparent" }
                            GradientStop { position: 0.2; color: Appearance.colors.colOnPrimaryContainer }
                            GradientStop { position: 0.8; color: Appearance.colors.colOnPrimaryContainer }
                            GradientStop { position: 1.0; color: "transparent" }
                        }
                        opacity: 0.15
                    }
                }

                Item {
                    width: parent.width
                    height: root.showLyrics ? 250 : 0
                    visible: root.showLyrics

                    Lyrics {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        textAlignment: Text.AlignHCenter
                        textColor: Appearance.colors.colOnPrimaryContainer
                        activeColor: Appearance.colors.colPrimary
                        dimColor: Appearance.colors.colSubtext
                        indicatorColor: Appearance.colors.colPrimary
                        indicatorShapeColor: Appearance.colors.colOnPrimary
                    }
                }
            }
        }

        // 2x3
        Component {
            id: twoByThreeContent

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                Rectangle {
                    id: labelArea
                    Layout.fillWidth: true
                    Layout.preferredHeight: 82
                    color: Appearance.colors.colSurfaceContainerLow
                    topLeftRadius: root.auroraStyle ? 16 : card.radius
                    topRightRadius: card.radius
                    bottomLeftRadius: 0
                    bottomRightRadius: root.auroraStyle ? 16 : 0

                    RowLayout {
                        anchors {
                            fill: parent
                            leftMargin: 14
                            rightMargin: 16
                            topMargin: 14
                            bottomMargin: 14
                        }
                        spacing: 12

                        Rectangle {
                            id: labelArt
                            Layout.preferredWidth: 54
                            Layout.preferredHeight: 54
                            Layout.alignment: Qt.AlignVCenter
                            color: Appearance.colors.colPrimaryContainer
                            radius: Appearance.rounding?.normal ?? 12
                            clip: true
                            layer.enabled: true
                            layer.effect: OpacityMask {
                                maskSource: Rectangle {
                                    width: labelArt.width
                                    height: labelArt.height
                                    radius: labelArt.radius
                                }
                            }

                            StyledImage {
                                anchors.fill: parent
                                source: root.displayedArtFilePath
                                fillMode: Image.PreserveAspectCrop
                                cache: false
                                antialiasing: true
                                sourceSize.width: labelArt.width * 2
                                sourceSize.height: labelArt.height * 2
                                visible: root.displayedArtFilePath !== ""
                            }

                            MaterialSymbol {
                                anchors.centerIn: parent
                                fill: 1
                                text: "music_note"
                                iconSize: 22
                                color: Appearance.colors.colOnPrimaryContainer
                                visible: root.displayedArtFilePath === ""
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 2

                            StyledText {
                                Layout.fillWidth: true
                                text: root.currentPlayer?.trackTitle ?? Translation.tr("Play")
                                font.pixelSize: Appearance.font.pixelSize.small
                                font.weight: Font.DemiBold
                                font.italic: true
                                color: Appearance.colors.colOnPrimaryContainer
                                elide: Text.ElideRight
                            }
                            StyledText {
                                Layout.fillWidth: true
                                text: root.currentPlayer?.trackArtist ?? "Something"
                                font.pixelSize: Appearance.font.pixelSize.smaller
                                color: Appearance.colors.colOnPrimaryContainer
                                opacity: 0.65
                                elide: Text.ElideRight
                            }
                        }

                        // Controls
                        RowLayout { 
                            spacing: 2 // There were buttons here but I removed them.

                            MaterialShapeWrappedMaterialSymbol {
                                shape: MaterialShape.Shape.Cookie12Sided
                                color: Appearance.colors.colPrimary
                                colSymbol: Appearance.colors.colOnPrimary
                                text: root.currentPlayer?.isPlaying ? "pause" : "play_arrow"
                                iconSize: root.buttonIconSize + 10
                                fill: 1
                                padding: 6

                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    onClicked: (mouse) => {
                                        if (mouse.button === Qt.RightButton) {
                                            root.currentPlayer?.next()
                                        } else {
                                            root.currentPlayer?.togglePlaying()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: ColorUtils.transparentize(Appearance.colors.colOnPrimaryContainer, 0.88)
                    topLeftRadius: 0
                    topRightRadius: root.auroraStyle ? 16 : 0
                    bottomLeftRadius: root.auroraStyle ? 16 : card.radius
                    bottomRightRadius: card.radius
                    clip: true

                    Lyrics {
                        anchors.fill: parent
                        anchors.margins: 10
                        textAlignment: Text.AlignHCenter
                        textColor: Appearance.colors.colOnPrimaryContainer
                        activeColor: Appearance.colors.colPrimary
                        dimColor: Appearance.colors.colSubtext
                        indicatorColor: Appearance.colors.colPrimary
                        indicatorShapeColor: Appearance.colors.colOnPrimary
                    }
                }
            }
        }

        ResizeHandler {
            anchorItem: card
            hoverActive: root.containsMouse
            locked: Config.options.background.widgetsLocked
            currentWidth: root.widgetWidth
            resizeMode: "diagonal"
            onResizedXY: (dx, dy, startWidth) => { root.sizeMode = root.modeForDrag(dx, dy, startWidth) }
            onResizeFinished: { root.configEntry.sizeMode = root.sizeMode }
        }
    }
}
