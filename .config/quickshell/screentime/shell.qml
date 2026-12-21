import QtQuick
import QtQuick.Controls
import QtCore
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root
    property bool opened: false
    property string app: ToplevelManager.activeToplevel?.appId ?? ""
    property string today: Qt.formatDate(new Date(), "yyyy-MM-dd")
    property int offset: 0
    property string day: {
        let date = new Date(today + "T12:00:00")
        date.setDate(date.getDate() - offset)
        return Qt.formatDate(date, "yyyy-MM-dd")
    }
    property var times: ({})
    Component.onCompleted: times = JSON.parse(db.value(today, "{}"))
    property var shown: {
        return offset ? JSON.parse(db.value(day, "{}")) : times
    }
    property string order: JSON.stringify(Object.keys(shown).sort((a,b) => shown[b]-shown[a]))
    property var apps: JSON.parse(order)
    property int total: apps.reduce((s,a) => s+shown[a], 0)
    function duration(s) {
        if (s < 60) return s + "s"
        return (s >= 3600 ? Math.floor(s/3600)+"h " : "") + Math.floor(s/60)%60 + "m"
    }
    function save() {
        db.setValue(today, JSON.stringify(times))
        db.sync()
    }
    Settings {
        id: db
        location: "file://" + Quickshell.env("HOME") + "/.local/share/screentime/usage.ini"
    }
    IdleMonitor { id: idle; timeout: 300 }
    Timer {
        interval: 1000
        running: true
        repeat: true
        property int ticks: 0
        onTriggered: {
            const day = Qt.formatDate(new Date(), "yyyy-MM-dd")
            if (day !== root.today) {
                root.save()
                root.today = day
                root.times = JSON.parse(db.value(day, "{}"))
            }
            if (root.app && !idle.isIdle) {
                const a = root.app
                root.times[a] = (Number(root.times[a]) || 0) + 1
                root.timesChanged()
                if (!root.offset) root.shownChanged()
            }
            if (++ticks % 10 === 0) root.save()
        }
    }
    IpcHandler {
        target: "panel"
        function toggle(): void {
            root.offset = 0
            root.opened = !root.opened
        }
        function status(): string { return JSON.stringify([root.opened,root.app,idle.isIdle,root.total]) }
    }
    PanelWindow {
        visible: root.opened
        anchors { top: true; right: true }
        margins { top: 52; right: 18 }
        exclusiveZone: 0
        implicitWidth: 354
        implicitHeight: 218 + Math.min(6, Math.max(1,root.apps.length))*58
        color: "transparent"
        Rectangle {
            anchors.fill: parent
            radius: 24
            color: "#171922"
            border.color: "#373b49"
            component LabelText: Text {
                color: "#ececf6"
                font.pixelSize: 14
                textFormat: Text.PlainText
            }
            component Action: Rectangle {
                property string glyph
                signal clicked()
                width: 30; height: 30; radius: 15
                opacity: enabled ? 1 : 0.3
                color: mouse.containsMouse ? "#474b60" : "#292c39"
                LabelText { anchors.centerIn: parent; text: parent.glyph; font.pixelSize: 19 }
                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: parent.clicked()
                }
            }
            Column {
                anchors.fill: parent
                anchors.margins: 22
                Item {
                    width: parent.width; height: 46
                    LabelText { text: "Screen time"; font.pixelSize: 21; font.bold: true }
                    Action { anchors.right: parent.right; glyph: "×"; onClicked: root.opened = false }
                }
                Item {
                    width: parent.width; height: 38
                    LabelText {
                        y: 5
                        color: "#b6bcce"
                        text: root.offset ? Qt.formatDate(new Date(root.day+"T12:00:00"), "ddd, d MMM yyyy") : "Today"
                    }
                    Row {
                        anchors.right: parent.right; spacing: 6
                        Action { glyph: "‹"; onClicked: root.offset++ }
                        Action { glyph: "›"; enabled: root.offset > 0; onClicked: root.offset-- }
                    }
                }
                LabelText { height: 58; text: root.duration(root.total); font.pixelSize: 36; font.bold: true; color: "#b9afff" }
                ListView {
                    width: parent.width
                    height: parent.height - 174
                    clip: true
                    model: root.apps
                    ScrollBar.vertical: ScrollBar {}
                    LabelText { visible: !root.apps.length; text: "No activity recorded"; color: "#a0a5ba" }
                    delegate: Item {
                        required property string modelData
                        required property int index
                        width: ListView.view.width - 10; height: 58
                        property int seconds: root.shown[modelData] || 0
                        property color tint: ["#b9afff","#82dfca","#ffbf90","#90caff","#f5a9ce"][index%5]
                        LabelText {
                            width: parent.width - 90; elide: Text.ElideMiddle
                            text: modelData
                        }
                        LabelText { anchors.right: parent.right; text: root.duration(parent.seconds); color: parent.tint }
                        Rectangle {
                            y: 28; height: 6; radius: 3; width: parent.width; color: "#303342"
                            Rectangle {
                                height: 6; radius: 3; color: parent.parent.tint
                                width: Math.max(3,parent.width*parent.parent.seconds/Math.max(1,root.total))
                            }
                        }
                    }
                }
                LabelText {
                    y: 4; width: parent.width; elide: Text.ElideRight; font.pixelSize: 12
                    color: "#82dfca"
                    text: idle.isIdle || !root.app ? "Paused" : "●   Tracking  ·  " + root.app
                }
            }
        }
    }
}
