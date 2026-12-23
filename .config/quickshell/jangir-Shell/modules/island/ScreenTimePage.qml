pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtCore
import Quickshell
import "."

Item {
    id: page
    property int offset: 0
    property string day
    property var usage: ({})
    readonly property string ranking: JSON.stringify(Object.keys(usage).sort((a,b) => usage[b] - usage[a]))
    readonly property var apps: JSON.parse(ranking)
    readonly property int total: apps.reduce((sum, app) => sum + usage[app], 0)
    readonly property var palette: ["#9baeff", "#64d9c4", "#ffb88c", "#d49bff", "#84caff"]
    function duration(s) {
        if (s < 60) return s + "s"
        return (s >= 3600 ? Math.floor(s / 3600) + "h " : "") + Math.floor(s / 60) % 60 + "m"
    }
    // The separate tracker owns writes and flushes its counters every ten seconds.
    Settings {
        id: db
        location: "file://" + Quickshell.env("HOME") + "/.local/share/screentime/usage.ini"
    }
    function refresh() {
        const date = new Date()
        date.setDate(date.getDate() - offset)
        day = Qt.formatDate(date, "ddd, d MMM yyyy")
        db.sync()
        const raw = db.value(Qt.formatDate(date, "yyyy-MM-dd"), "{}")
        try {
            const before = list.contentY
            usage = JSON.parse(raw)
            list.contentY = before
        } catch (e) { usage = ({}) }
    }
    onVisibleChanged: {
        if (visible) {
            if (offset) offset = 0
            else refresh()
            list.positionViewAtBeginning()
        }
    }
    onOffsetChanged: { refresh(); list.positionViewAtBeginning() }
    Timer { running: page.visible; repeat: true; interval: 10000; onTriggered: page.refresh() }
    component Caption: Text {
        color: Theme.foreground
        font.pixelSize: 14
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }
    Rectangle {
        id: summary
        width: parent.width
        height: 144
        radius: 22
        border.color: Theme.alpha(Theme.foreground, 0.12)
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#386f8cff" }
            GradientStop { position: 1; color: "#2070d6c8" }
        }
        Caption { x: 18; y: 15; text: "Screen Time"; font.weight: Font.DemiBold; font.pixelSize: 17 }
        Caption { x: 16; y: 39; text: page.duration(page.total); font.pixelSize: 36; font.weight: Font.DemiBold }
        Caption { x: 18; y: 88; text: (page.offset ? "" : "Today  ·  ") + page.day; color: Theme.muted; font.pixelSize: 13 }
        Row {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 14
            spacing: 5
            IslandAction { width: 34; height: 34; label: ""; icon: "chevron_left"; onClicked: page.offset++ }
            IslandAction { width: 34; height: 34; label: ""; icon: "chevron_right"; enabled: page.offset > 0; opacity: enabled ? 1 : 0.32; onClicked: page.offset-- }
        }
        Rectangle {
            x: 18; y: 116; width: parent.width - 36; height: 9; radius: 4.5
            color: Theme.alpha(Theme.foreground, 0.09)
            Row {
                anchors.fill: parent
                Repeater {
                    model: page.apps
                    Rectangle {
                        required property string modelData
                        required property int index
                        width: parent.width * page.usage[modelData] / Math.max(1, page.total)
                        height: 9
                        radius: Math.min(width / 2, 4.5)
                        color: page.palette[index % page.palette.length]
                    }
                }
            }
        }
    }
    Caption {
        x: 12; y: 161; text: "Most used"; font.weight: Font.DemiBold
    }
    Caption {
        anchors.right: parent.right; anchors.rightMargin: 12; y: 161
        text: page.apps.length + (page.apps.length === 1 ? " app" : " apps")
        color: Theme.muted
    }
    ListView {
        id: list
        anchors.fill: parent
        anchors.topMargin: 192
        anchors.bottomMargin: 9
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: page.apps
        ScrollBar.vertical: ScrollBar {}
        Caption { anchors.centerIn: parent; visible: !page.apps.length; text: "No activity recorded"; color: Theme.muted }
        delegate: Item {
            id: row
            required property string modelData
            required property int index
            readonly property int seconds: page.usage[modelData] || 0
            width: ListView.view.width
            height: 49
            Caption { x: 12; width: parent.width - 116; text: row.modelData; elide: Text.ElideMiddle }
            Caption { anchors.right: parent.right; anchors.rightMargin: 12; text: page.duration(row.seconds); color: Theme.muted }
            Rectangle {
                x: 12; y: 26; width: parent.width - 24; height: 5; radius: 3
                color: Theme.alpha(Theme.foreground, 0.09)
                Rectangle {
                    height: 5; radius: 3
                    width: Math.max(3, parent.width * row.seconds / Math.max(1,page.total))
                    color: page.palette[row.index % page.palette.length]
                }
            }
        }
    }
}
