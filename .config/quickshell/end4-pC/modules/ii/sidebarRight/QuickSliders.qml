import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower

Rectangle {
    id: root
    WindowGlass {
        anchors.fill: parent
        glassEnabled: (parent?.color.a ?? 0) > 0
        cardRadius: parent?.radius ?? 0
        tint: parent?.color ?? 'transparent'
    }

    property var screen: root.QsWindow.window?.screen
    property var brightnessMonitor: Brightness.getMonitorForScreen(screen)

    implicitWidth: contentItem.implicitWidth + root.horizontalPadding * 2
    implicitHeight: contentItem.implicitHeight + root.verticalPadding * 2
    radius: 18
    color: Appearance.m3colors.darkmode ? "#a644474f" : "#bcffffff"
    border.color: Appearance.m3colors.darkmode ? "#32ffffff" : "#19000000"
    property real verticalPadding: 8
    property real horizontalPadding: 16

    Column {
        id: contentItem
        anchors {
            fill: parent
            leftMargin: root.horizontalPadding
            rightMargin: root.horizontalPadding
            topMargin: root.verticalPadding
            bottomMargin: root.verticalPadding
        }

        Loader {
            anchors {
                left: parent.left
                right: parent.right
            }
            visible: active
            active: Config.options.sidebar.quickSliders.showBrightness
            sourceComponent: QuickSlider {
                materialSymbol: "brightness_medium"
                secondaryMaterialSymbol: "wb_twilight"
                value: Hyprsunset.gamma === 100? 0.3 + root.brightnessMonitor?.brightness * 0.7 : (Hyprsunset.gamma - Hyprsunset.gammaLowerLimit) / (100 - Hyprsunset.gammaLowerLimit) * 0.3
                tooltipContent: Hyprsunset.gamma === 100 ? `${Math.round(root.brightnessMonitor?.brightness * 100)}%` : `${Translation.tr("Gamma")} ${Hyprsunset.gamma}%`
                onMoved: {
                    if (value >= 0.3) {
                        // 0.3 - 1.0 brightness
                        root.brightnessMonitor.setBrightness((value - 0.3) / 0.7);
                        if (Hyprsunset.gamma !== 100) {
                            Hyprsunset.setGamma(100);
                        }
                    } else {
                        // 0 - 0.3 gamma
                        if (root.brightnessMonitor.brightness !== 0) {
                            root.brightnessMonitor.setBrightness(0);
                        }
                        Hyprsunset.setGamma((value / 0.3 * (100 - Hyprsunset.gammaLowerLimit) + Hyprsunset.gammaLowerLimit));
                    }
                }
            }
        }

        Loader {
            anchors { left: parent.left; right: parent.right }
            visible: active
            active: Config.options.sidebar.quickSliders.showVolume
            sourceComponent: QuickSlider {
                materialSymbol: "volume_up"
                value: Audio.sink?.audio?.volume ?? 0
                onMoved: {
                    if (Audio.sink?.audio)
                        Audio.sink.audio.volume = value
                }
            }
        }

        Loader {
            anchors { left: parent.left; right: parent.right }
            visible: active
            active: Config.options.sidebar.quickSliders.showMic
            sourceComponent: QuickSlider {
                materialSymbol: "mic"
                value: Audio.source?.audio?.volume ?? 0
                onMoved: {
                    if (Audio.source?.audio)
                        Audio.source.audio.volume = value
                }
            }
        }
    }

    component QuickSlider: Slider { 
        id: quickSlider
        property string tooltipContent: Math.round(value * 100) + "%"
        StyledToolTip { extraVisibleCondition: quickSlider.pressed; text: quickSlider.tooltipContent }
        required property string materialSymbol
        property string secondaryMaterialSymbol
        implicitHeight: 40
        padding: 0
        leftPadding: 0
        rightPadding: 0
        background: Rectangle {
            y: (quickSlider.height - height) / 2
            width: quickSlider.width
            height: 26
            radius: 13
            color: "#42000000"
            border.color: "#22ffffff"
            Rectangle {
                height: parent.height
                width: height + (parent.width - height) * quickSlider.position
                radius: height / 2
                color: "#f6f7fb"
            }
            MaterialSymbol {
                anchors.left: parent.left
                anchors.leftMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                iconSize: 17
                color: "#565960"
                text: quickSlider.secondaryMaterialSymbol && quickSlider.value < 0.3 ? quickSlider.secondaryMaterialSymbol : quickSlider.materialSymbol
            }
        }
        handle: Rectangle {
            implicitWidth: 26
            implicitHeight: 26
            x: (quickSlider.width - width) * quickSlider.visualPosition
            y: (quickSlider.height - height) / 2
            radius: width / 2
            color: quickSlider.position < 0.09 ? "transparent" : "white"
            border.color: "#25000000"
        }
    }
}
