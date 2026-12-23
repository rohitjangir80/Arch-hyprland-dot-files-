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
    Component.onCompleted: ResourceUsage.consumers++
    Component.onDestruction: ResourceUsage.consumers--
    id: root
    configEntryName: "resources"
    hoverEnabled: true

    property real widgetWidth: 420
    property real cardSpacing: 12
    property real cardHeight: 120
    property real cardWidth: (widgetWidth - cardSpacing * 2) / 3
    property bool isVertical: root.configEntry.vertical ?? false
    property bool hasBattery: Battery.available

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    component StatCard: WidgetCard {
        id: statCard
        property string icon: ""
        property string value: ""
        property string label: ""
        implicitWidth: root.cardWidth
        implicitHeight: root.cardHeight
        widget: root
        auroraAccent: label === "CPU" ? (root.wallPalette?.third ?? "#82d9ff") : label === "RAM" ? (root.wallPalette?.secondary ?? "#c9adff") : (root.wallPalette?.primary ?? "#8de6d2")
        Rectangle {
            anchors.fill: parent
            radius: statCard.radius
            border.color: Qt.alpha(statCard.auroraAccent, 0.32)
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha(Qt.tint((root.wallPalette?.base ?? "#17232e"), Qt.alpha(statCard.auroraAccent, 0.15)), 1 - root.glassLevel * 0.47) }
                GradientStop { position: 1; color: Qt.alpha((root.wallPalette?.base ?? "#151d2c"), 1 - root.glassLevel * 0.47) }
            }
        }
        Canvas {
            id: gauge
            anchors.centerIn: parent
            width: 104; height: 104
            property real fraction: Math.max(0,Math.min(1,(parseInt(statCard.value) || 0)/100))
            Behavior on fraction { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
            readonly property color arcColor: statCard.auroraAccent
            onArcColorChanged: requestPaint()
            onFractionChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0,0,width,height)
                ctx.lineCap = "round"
                ctx.lineWidth = 5
                const start = Math.PI * 0.74
                const sweep = Math.PI * 1.52
                ctx.strokeStyle = "#25ffffff"
                ctx.beginPath()
                ctx.arc(52,52,46,start,start+sweep)
                ctx.stroke()
                if (fraction > 0) {
                    ctx.strokeStyle = arcColor
                    ctx.beginPath()
                    ctx.arc(52,52,46,start,start+sweep*fraction)
                    ctx.stroke()
                }
            }
        }
        MaterialSymbol {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 26
            text: statCard.icon
            iconSize: 20
            color: statCard.auroraAccent
            fill: 1
        }
        Text {
            anchors.centerIn: parent
            text: statCard.value
            font { pixelSize: 23; weight: Font.DemiBold }
            color: "#f3f8ff"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 87
            text: statCard.label.toUpperCase()
            font { pixelSize: 10; weight: Font.Bold; letterSpacing: 1.1 }
            color: statCard.auroraAccent
        }
    }

    Grid {
        id: row
        columns: root.isVertical ? 1 : 3
        rows: root.isVertical ? 3 : 1
        spacing: root.cardSpacing

        Behavior on columns {
            NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
        }

        StatCard {
            icon: "developer_board"
            value: Math.round(ResourceUsage.cpuUsage * 100) + "%"
            label: "CPU"
        }
        StatCard {
            icon: "memory"
            value: Math.round(ResourceUsage.memoryUsedPercentage * 100) + "%"
            label: "RAM"
        }
        StatCard {
            icon: root.hasBattery ? "battery_full" : "storage"
            value: root.hasBattery
                ? Math.round(Battery.percentage * 100) + "%"
                : Math.round(ResourceUsage.diskUsedPercentage * 100) + "%"
            label: root.hasBattery ? "Battery" : "Disk"
        }
    }
    WidgetFlipHandle {
        anchorItem: root
        hoverActive: root.containsMouse
        locked: Config.options.background.widgetsLocked
        onClicked: {
            root.isVertical = !root.isVertical
            root.configEntry.vertical = root.isVertical
        }
    }
}
