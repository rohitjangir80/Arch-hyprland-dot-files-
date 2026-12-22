pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.modules.common.widgets as Widgets
import "."

Item {
    id: page
    readonly property string helper: Quickshell.env("HOME") + "/.local/bin/cache-panel"
    property var dataSet: ({rows: [], used: 0, free: ""})
    property var chosen: []
    property bool inspect: false
    property bool review: false
    property string status: ""
    readonly property var rows: dataSet.rows.filter(r => review ? chosen.includes(r.token) : r.manual === inspect)
    function size(bytes) {
        return bytes >= 1073741824 ? (bytes / 1073741824).toFixed(1) + " GiB" : (bytes / 1048576).toFixed(1) + " MiB"
    }
    function total(selected) {
        return size(dataSet.rows.reduce((sum,r) => sum + (!r.manual && (!selected || chosen.includes(r.token)) ? r.size : 0), 0))
    }
    function run(confirm) {
        if (worker.running) return
        worker.command = confirm ? [helper, "--confirmed", ...chosen] : [helper, "--scan"]
        status = confirm ? "Clearing caches…" : "Scanning storage…"
        chosen = []
        review = false
        worker.running = true
    }
    onVisibleChanged: {
        chosen = []
        inspect = false
        review = false
        if (visible) run(false)
    }
    Process {
        id: worker
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    page.dataSet = JSON.parse(text)
                    page.status = page.dataSet.message
                } catch (e) { page.status = "Scan failed · tap refresh" }
            }
        }
    }
    component Caption: Text {
        color: Theme.foreground
        font.pixelSize: 13
        elide: Text.ElideRight
        textFormat: Text.PlainText
    }
    Rectangle {
        id: summary
        width: parent.width; height: 94; radius: 20
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Theme.alpha(Theme.panelAccent, 0.21) }
            GradientStop { position: 1; color: Theme.alpha(Theme.panelEnd, 0.09) }
        }
        Caption { x: 16; y: 10; text: page.review ? "Permanently delete these caches?" : "Rebuildable caches"; font.weight: Font.DemiBold }
        Caption { x: 15; y: 29; text: page.total(page.review); font.pixelSize: 27; font.weight: Font.DemiBold }
        Caption { anchors.right: parent.right; anchors.rightMargin: 66; y: 40; text: page.dataSet.free + " free"; color: Theme.muted }
        IslandAction {
            anchors.right: parent.right; anchors.rightMargin: 14; y: 19
            width: 36; height: 36; label: ""; icon: "refresh"
            enabled: !worker.running && !page.review; opacity: enabled ? 1 : 0.4
            onClicked: page.run(false)
        }
        Rectangle {
            x: 16; y: 73; width: parent.width - 32; height: 6; radius: 3
            color: Theme.alpha(Theme.foreground, 0.12)
            Rectangle { width: parent.width * page.dataSet.used; height: 6; radius: 3; color: Theme.panelAccent }
        }
    }
    RowLayout {
        y: 103; width: parent.width; height: 34; visible: !page.review
        IslandAction { label: "Caches"; icon: "cached"; selected: !page.inspect; onClicked: page.inspect = false }
        IslandAction { label: "Inspect only"; icon: "folder_open"; selected: page.inspect; onClicked: page.inspect = true }
    }
    Caption { y: 111; width: parent.width; visible: page.review; text: "Files bypass Trash. Quit related apps and pause builds first."; color: Theme.error }
    ListView {
        id: list
        y: 146; width: parent.width; height: Math.max(0, parent.height - 197)
        clip: true; spacing: 6; model: page.rows
        enabled: !worker.running
        boundsBehavior: Flickable.StopAtBounds
        onModelChanged: positionViewAtBeginning()
        delegate: Rectangle {
            id: tile
            required property var modelData
            readonly property bool checked: page.chosen.includes(modelData.token)
            width: list.width; height: 55; radius: 15
            color: checked || hover.hovered ? Theme.alpha(Theme.panelAccent, 0.17) : Theme.tile
            Widgets.MaterialSymbol {
                x: 13; anchors.verticalCenter: parent.verticalCenter; iconSize: 21
                text: tile.modelData.manual ? "folder_open" : tile.modelData.locked ? "lock" : tile.checked ? "check_circle" : "radio_button_unchecked"
                color: tile.checked ? Theme.panelAccent : Theme.muted
            }
            Caption { x: 45; y: 8; width: parent.width - 140; text: tile.modelData.name; font.weight: Font.DemiBold }
            Caption { x: 45; y: 29; width: parent.width - 55; text: tile.modelData.locked ? "App running · close and refresh" : tile.modelData.hint; color: Theme.muted; font.pixelSize: 12 }
            Caption { y: 8; anchors.right: parent.right; anchors.rightMargin: 14; text: page.size(tile.modelData.size); color: Theme.panelAccent }
            HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
            TapHandler {
                enabled: !page.review && !tile.modelData.locked
                onTapped: {
                    const r = tile.modelData
                    if (r.manual) Quickshell.execDetached([page.helper, "--inspect", r.name])
                    else page.chosen = tile.checked ? page.chosen.filter(t => t !== r.token) : [...page.chosen, r.token]
                }
            }
        }
    }
    RowLayout {
        anchors.bottom: parent.bottom; anchors.bottomMargin: 7; width: parent.width; height: 35
        Caption {
            Layout.fillWidth: true
            visible: !page.review
            text: page.chosen.length ? page.total(true) + " selected" : page.status || (page.inspect ? "Open a folder to inspect it" : page.rows.length ? "Select caches to clear" : "No caches found")
        }
        IslandAction { visible: page.review; label: "Cancel"; icon: "close"; onClicked: page.review = false }
        IslandAction {
            Layout.fillWidth: page.review; Layout.preferredWidth: 132
            visible: !page.inspect
            enabled: page.chosen.length > 0 && !worker.running
            selected: enabled
            label: page.review ? "Delete files" : "Review"
            icon: page.review ? "delete" : "arrow_forward"
            onClicked: {
                if (page.review) page.run(true)
                else page.review = true
            }
        }
    }
}
