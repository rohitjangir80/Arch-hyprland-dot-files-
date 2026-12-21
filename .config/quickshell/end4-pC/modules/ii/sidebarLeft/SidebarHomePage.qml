import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell.Services.Mpris
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions

Item {
    id: root

    required property var pages
    property bool active: true
    signal pageRequested(string key)

    readonly property var liveMatches: Football.matches.filter(match => Football.isLiveish(match))
    readonly property var nextMatch: {
        const now = Date.now();
        const upcoming = Football.matches
            .filter(match => match.state === "pre" && new Date(match.date).getTime() > now)
            .sort((a, b) => new Date(a.date).getTime() - new Date(b.date).getTime());
        return upcoming.length > 0 ? upcoming[0] : null;
    }
    readonly property var player: MprisController.activePlayer

    function subtitleFor(key) {
        switch (key) {
        case "ai": {
            const name = Ai.models[Ai.currentModelId]?.name ?? "";
            const count = Ai.messageIDs.length;
            return count > 0 ? `${name} · ${Translation.tr("%1 messages").arg(count)}` : name;
        }
        case "translator":
            return Translation.tr("Translate text");
        case "media":
            return root.player ? `${root.player.trackTitle || Translation.tr("Unknown Title")} · ${root.player.trackArtist || Translation.tr("Unknown Artist")}` : Translation.tr("Nothing playing");
        case "sports":
            if (root.liveMatches.length > 0) return Translation.tr("%1 live now").arg(root.liveMatches.length);
            if (root.nextMatch) return `${root.nextMatch.home.name} – ${root.nextMatch.away.name} · ${Qt.formatDateTime(new Date(root.nextMatch.date), "ddd HH:mm")}`;
            return Translation.tr("No matches");
        case "anime":
            return Translation.tr("Browse images");
        default:
            return "";
        }
    }

    function isLive(key) {
        if (key === "media") return root.player?.isPlaying ?? false;
        if (key === "sports") return root.liveMatches.length > 0;
        return false;
    }

    Flickable {
        id: flick
        anchors.fill: parent
        contentWidth: width
        contentHeight: column.height + 20
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: column
            x: 10
            y: 10
            width: flick.width - 20
            height: Math.max(implicitHeight, flick.height - 20)
            spacing: 10

            SidebarPop {
                id: clockCard
                Layout.fillWidth: true
                implicitHeight: 176
                active: root.active
                animIndex: 3

                travelY: 10

                ClippingRectangle {
                    anchors.fill: parent
                    radius: 20
                    color: "#21385a"
                    Item {
                        anchors.fill: parent
                        Rectangle {
                            anchors.fill: parent
                            gradient: Gradient {
                                GradientStop { position: 0; color: "#235799" }
                                GradientStop { position: 1; color: "#6591bb" }
                            }
                        }
                        Rectangle {
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 18
                            width: 76
                            height: width
                            radius: 38
                            color: "#efeff3"
                            Repeater {
                                model: 12
                                Item {
                                    required property int index
                                    anchors.fill: parent
                                    rotation: index * 30
                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        y: 4
                                        width: 2
                                        height: 6
                                        color: "#484950"
                                    }
                                }
                            }
                            Repeater {
                                model: 2
                                Rectangle {
                                    required property int index
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    height: index ? 27 : 18
                                    width: index ? 2 : 4
                                    radius: 2
                                    y: parent.height / 2 - height
                                    transformOrigin: Item.Bottom
                                    color: "#1d1e22"
                                    rotation: index ? DateTime.clock.date.getMinutes() * 6 : DateTime.clock.date.getHours() * 30 + DateTime.clock.date.getMinutes() / 2
                                }
                            }
                            Rectangle {
                                anchors.centerIn: parent
                                width: 6
                                height: 6
                                radius: 3
                                color: "#ff9500"
                            }
                        }

                        ColumnLayout {
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.margins: 16
                            spacing: 0

                            StyledText {
                                text: Qt.locale().toString(DateTime.clock.date, "ddd, MMM d")
                                font.pixelSize: Appearance.font.pixelSize.normal
                                font.weight: Font.Medium
                                color: "white"
                            }

                            StyledText {
                                text: DateTime.use12HourFormat ? DateTime.time.replace(/\s*[ap]\.?\s?m\.?\s*$/i, "") : DateTime.time
                                color: "white"
                                font {
                                    pixelSize: 56
                                    weight: Font.Light
                                }
                            }

                            StyledText {
                                Layout.topMargin: -10
                                visible: DateTime.use12HourFormat
                                text: Qt.locale().toString(DateTime.clock.date, "AP")
                                font.pixelSize: Appearance.font.pixelSize.normal
                                font.weight: Font.Medium
                                color: "white"
                            }
                        }

                        ColumnLayout {
                            anchors.left: parent.left
                            anchors.bottom: parent.bottom
                            anchors.margins: 16
                            spacing: 0

                            StyledText {
                                text: Weather.data.city
                                font.pixelSize: Appearance.font.pixelSize.normal
                                font.weight: Font.DemiBold
                                color: "white"
                            }

                            StyledText {
                                text: [Weather.data.temp, Weather.data.description].filter(part => part && part.length > 0).join(" · ")
                                font.pixelSize: Appearance.font.pixelSize.small
                                color: "white"
                                opacity: 0.7
                            }
                        }
                    }
                }
            }

            GridLayout {
                id: cardGrid
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: 2
                rowSpacing: 10
                columnSpacing: 10

                Repeater {
                    model: root.pages
                    delegate: SidebarHomeCard {
                        id: homeCard
                        required property var modelData
                        required property int index

                        readonly property bool lastOdd: index === root.pages.length - 1 && root.pages.length % 2 === 1

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 138
                        Layout.columnSpan: lastOdd ? 2 : 1
                        Layout.preferredWidth: 1

                        icon: modelData.icon
                        title: modelData.name
                        subtitle: root.subtitleFor(modelData.key)
                        live: root.isLive(modelData.key)
                        colContainer: Appearance.m3colors.darkmode ? "#a644474f" : "#bcffffff"
                        colOnContainer: Appearance.colors.colOnLayer1
                        colAccent: ({ai: "#7253da", translator: "#007aff", media: "#ed3153", sports: "#219e55", anime: "#e87924"})[modelData.key] ?? "#007aff"
                        active: root.active
                        animIndex: 4 + index

                        travelY: 10
                        onClicked: root.pageRequested(modelData.key)
                    }
                }
            }

            StyledText {
                Layout.fillWidth: true
                Layout.topMargin: 6
                visible: root.pages.length === 0
                horizontalAlignment: Text.AlignHCenter
                text: Translation.tr("Enable features in Settings to see them here")
                color: Appearance.colors.colSubtext
                wrapMode: Text.Wrap
            }
        }
    }
}
