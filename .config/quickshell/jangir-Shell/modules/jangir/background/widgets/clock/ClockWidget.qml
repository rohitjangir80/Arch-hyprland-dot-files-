import QtQuick
import QtQuick.Layouts
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.common.widgets
import qs.modules.common.widgets.widgetCanvas
import qs.modules.jangir.background.widgets

AbstractBackgroundWidget {
    id: root

    configEntryName: "clock"

    implicitHeight: contentColumn.implicitHeight
    implicitWidth: contentColumn.implicitWidth

    readonly property string clockStyle: GlobalStates.screenLocked ? Config.options.background.widgets.clock.styleLocked : Config.options.background.widgets.clock.style
    readonly property bool forceCenter: (GlobalStates.screenLocked && Config.options.lock.centerClock)
    readonly property bool shouldShow: (!Config.options.background.widgets.clock.showOnlyWhenLocked || GlobalStates.screenLocked)
    readonly property string customClockColorKey: Config.options.background.widgets.clock.color ?? ""
    readonly property color resolvedClockColor: {
        if (customClockColorKey === "") return root.colText;
        const propName = "col" + customClockColorKey.charAt(0).toUpperCase() + customClockColorKey.slice(1);
        return Appearance.colors[propName] ?? root.colText;
    }
    property bool wallpaperSafetyTriggered: false
    needsColText: clockStyle === "daily"
    // Fixed positions use the free-placement path without moving the saved drag point.
    readonly property string positionMode: configEntry.placementStrategy
    readonly property int anchorIndex: positionMode.startsWith("anchor") ? Number(positionMode.slice(6)) : -1
    placementStrategy: anchorIndex >= 0 ? "free" : positionMode
    draggable: positionMode === "free" && !Config.options.background.widgetsLocked && !forceCenter
    visibleWhenLocked: !Config.options.lock.centerClock || Config.options.lock.showWidgets

    function coordinate(space, slot, margin, saved, automatic) {
        const span = Math.max(0, space);
        if (forceCenter) return span / 2;
        if (anchorIndex < 0)
            return positionMode === "free" ? Math.max(0, Math.min(saved, span)) : automatic;
        const inset = Math.min(span / 2, margin);
        return slot === 0 ? inset : slot === 1 ? span / 2 : span - inset;
    }
    readonly property real clockX: coordinate(screenWidth - width, anchorIndex % 3, 40, configEntry.x, targetX)
    readonly property real clockY: coordinate(screenHeight - height, Math.floor(anchorIndex / 3), 64, configEntry.y, targetY)
    x: clockX
    y: clockY

    function restoreXYBinding() {
        root.x = Qt.binding(() => root.clockX);
        root.y = Qt.binding(() => root.clockY);
    }
    saveDragPosition: positionMode === "free" && !forceCenter

    readonly property int textHorizontalAlignment: Text.AlignHCenter

    Column {
        id: contentColumn
        anchors.centerIn: parent
        spacing: 10

        FadeLoader {
            anchors.horizontalCenter: parent.horizontalCenter
            shown: ["vesper", "sage", "dusk", "flip"].includes(root.clockStyle) && root.shouldShow
            fade: false
            sourceComponent: StudioClock {
                style: root.clockStyle
                now: DateTime.clock.date
                twelveHour: DateTime.use12HourFormat
            }
        }

        FadeLoader {
            id: dailyClockLoader
            anchors.horizontalCenter: parent.horizontalCenter
            shown: root.clockStyle === "daily" && (root.shouldShow)
            fade: false
            sourceComponent: DailyClock {
                colText: root.resolvedClockColor
            }
        }

        FadeLoader {
            anchors.horizontalCenter: parent.horizontalCenter
            shown: ["orbit", "aurora"].includes(root.clockStyle) && root.shouldShow
            fade: false
            sourceComponent: OrbitClock {
                id: orbit
                aurora: root.clockStyle === "aurora"
                readonly property var prefs: Config.options.background.widgets.clock.orbit
                frosted: backdrop.active
                Loader {
                    id: backdrop
                    anchors.fill: parent
                    z: -1
                    active: orbit.prefs.blurRadius > 0 && root.wallpaperItem !== null && !root.wallpaperSafetyTriggered
                    sourceComponent: FastBlurred {
                        cardRadius: orbit.radius
                        blurSource: root.wallpaperItem
                        blurRadius: orbit.prefs.blurRadius
                        tintOpacity: 0
                        trackX: root.x
                        trackY: root.y
                    }
                }
                now: DateTime.clock.date
                twelveHour: DateTime.use12HourFormat
                showDial: prefs.showDial
                showDate: prefs.showDate
                auroraEnd: root.wallPalette ? Qt.alpha(root.wallPalette.end, 0.86) : "#d34b4079"
                surface: root.wallPalette ? root.wallPalette.base : aurora ? "#172139" : prefs.wallpaperColors ? Appearance.m3colors.m3surface : "#19191d"
                ink: root.wallPalette ? "#f8fbff" : aurora ? "#f8fbff" : prefs.wallpaperColors ? Appearance.colors.colOnSurface : "#fafafa"
                accent: root.wallPalette ? root.wallPalette.primary : aurora ? "#7feadd" : prefs.wallpaperColors ? Appearance.colors.colPrimary : "#dedee4"
                satellite: root.wallPalette ? root.wallPalette.secondary : aurora ? "#edbaff" : prefs.wallpaperColors ? Appearance.colors.colTertiary : "#ffffff"
            }
        }

        FadeLoader {
            id: pixelClockLoader
            anchors.horizontalCenter: parent.horizontalCenter
            shown: root.clockStyle === "pixel" && (root.shouldShow)
            fade: false
            sourceComponent: PixelClock {
                wallpaperItem: root.wallpaperItem
                originX: root.x
                originY: root.y
            }
        }

        FadeLoader {
            id: quoteLoader
            anchors.horizontalCenter: parent.horizontalCenter
            shown: Config.options.background.widgets.clock.quote.enable && root.clockStyle === "pixel" && Config.options.background.widgets.clock.quote.text !== "" && root.shouldShow
            sourceComponent: CookieQuote {}
        }

        StatusRow {
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

    component StatusRow: Item {
        id: statusText
        implicitHeight: statusTextBg.implicitHeight
        implicitWidth: statusTextBg.implicitWidth
        StyledRectangularShadow {
            target: statusTextBg
            visible: statusTextBg.visible && ["sage", "dusk", "flip"].includes(root.clockStyle)
            opacity: statusTextBg.opacity
        }
        Rectangle {
            id: statusTextBg
            anchors.centerIn: parent
            clip: true
            opacity: (safetyStatusText.shown || lockStatusText.shown) ? 1 : 0
            visible: opacity > 0
            implicitHeight: statusTextRow.implicitHeight + 5 * 2
            implicitWidth: statusTextRow.implicitWidth + 5 * 2
            radius: Appearance.rounding.small
            color: ColorUtils.transparentize(Appearance.colors.colSecondaryContainer, ["sage", "dusk", "flip"].includes(root.clockStyle) ? 0 : 1)

            Behavior on implicitWidth {
                animation: Appearance.animation.elementResize.numberAnimation.createObject(this)
            }
            Behavior on implicitHeight {
                animation: Appearance.animation.elementResize.numberAnimation.createObject(this)
            }
            Behavior on opacity {
                animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
            }

            RowLayout {
                id: statusTextRow
                anchors.centerIn: parent
                spacing: 14
                Item {
                    Layout.fillWidth: root.textHorizontalAlignment !== Text.AlignLeft
                    implicitWidth: 1
                }
                ClockStatusText {
                    id: safetyStatusText
                    shown: root.wallpaperSafetyTriggered
                    statusIcon: "hide_image"
                    statusText: Translation.tr("Wallpaper safety enforced")
                }
                ClockStatusText {
                    id: lockStatusText
                    shown: GlobalStates.screenLocked && Config.options.lock.showLockedText
                    statusIcon: "lock"
                    statusText: Translation.tr("Locked")
                }
                Item {
                    Layout.fillWidth: root.textHorizontalAlignment !== Text.AlignRight
                    implicitWidth: 1
                }
            }
        }
    }

    component ClockStatusText: Row {
        id: statusTextRow
        property alias statusIcon: statusIconWidget.text
        property alias statusText: statusTextWidget.text
        property bool shown: true
        property color textColor: ["sage", "dusk", "flip"].includes(root.clockStyle) ? Appearance.colors.colOnSecondaryContainer : root.colText
        opacity: shown ? 1 : 0
        visible: opacity > 0
        Behavior on opacity {
            animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
        }
        spacing: 4
        MaterialSymbol {
            id: statusIconWidget
            anchors.verticalCenter: statusTextRow.verticalCenter
            iconSize: Appearance.font.pixelSize.huge
            color: statusTextRow.textColor
            style: Text.Raised
            styleColor: Appearance.colors.colShadow
        }
        ClockText {
            id: statusTextWidget
            color: statusTextRow.textColor
            horizontalAlignment: root.textHorizontalAlignment
            anchors.verticalCenter: statusTextRow.verticalCenter
            font {
                pixelSize: Appearance.font.pixelSize.large
                weight: Font.Normal
            }
            style: Text.Raised
            styleColor: Appearance.colors.colShadow
        }
    }
}
