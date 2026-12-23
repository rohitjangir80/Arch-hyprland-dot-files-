import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

Scope {
    id: root

    property string focusedScreenName: WM.compositor === "niri"
        ? (NiriBackend.focusedMonitor?.name ?? "")
        : (Hyprland.focusedMonitor?.name ?? "")

    property var focusedScreen: Quickshell.screens.find(s => s.name === root.focusedScreenName)
        ?? Quickshell.screens[0]

    Loader {
        id: sessionLoader
        active: GlobalStates.sessionOpen
        onActiveChanged: {
            if (sessionLoader.active)
                SessionWarnings.refresh();
        }

        Connections {
            target: GlobalStates
            function onScreenLockedChanged() {
                if (GlobalStates.screenLocked) {
                    GlobalStates.sessionOpen = false;
                }
            }
        }

        sourceComponent: PanelWindow { // Session menu
            id: sessionRoot
            screen: root.focusedScreen
            visible: sessionLoader.active


            function hide() {
                GlobalStates.sessionOpen = false;
            }

            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell:session"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            color: "#ed0a0b15"

            anchors {
                top: true
                left: true
                right: true
            }

            implicitWidth: root.focusedScreen?.width ?? 0
            implicitHeight: root.focusedScreen?.height ?? 0

            MouseArea {
                id: sessionMouseArea
                anchors.fill: parent
                onClicked: {
                    sessionRoot.hide();
                }
            }

            Rectangle {
                anchors.centerIn: parent
                width: contentColumn.implicitWidth + 48
                height: contentColumn.implicitHeight + 44
                radius: 34
                border.color: "#35c6c6ff"
                gradient: Gradient {
                    GradientStop { position: 0; color: "#30324e" }
                    GradientStop { position: .42; color: "#191b2b" }
                    GradientStop { position: 1; color: "#171824" }
                }
            }

            ColumnLayout { // Content column
                id: contentColumn
                anchors.centerIn: parent
                spacing: 15

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) {
                        sessionRoot.hide();
                    }
                }

                Item {
                    Layout.fillWidth: true
                    implicitHeight: 80
                    Column {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        StyledText {
                            text: Translation.tr("Session")
                            color: "#f6f3ff"
                            font.pixelSize: 32
                            font.weight: Font.DemiBold
                        }
                        StyledText {
                            text: DateTime.time + "   ·   " + DateTime.longDate
                            color: "#bec2e2"
                            font.pixelSize: 15
                        }
                    }
                    Canvas {
                        anchors.right: parent.right
                        width: 230
                        height: 80
                        onPaint: {
                            const ctx = getContext("2d")
                            ctx.clearRect(0,0,width,height)
                            const glow = ctx.createRadialGradient(171,39,8,171,39,39)
                            glow.addColorStop(0,"#555a90")
                            glow.addColorStop(1,"#00555a90")
                            ctx.fillStyle = glow
                            ctx.fillRect(0,0,width,height)
                            ctx.fillStyle = "#e2d9ff"
                            ctx.beginPath()
                            ctx.arc(171,39,25,-1.57,0,true)
                            ctx.bezierCurveTo(179,68,142,30,171,14)
                            ctx.fill()
                            for (const [x,y,r] of [[24,48,2],[65,23,4],[112,55,5],[132,15,2],[189,21,5],[211,53,3],[87,41,1],[55,60,1],[103,16,1],[127,37,1],[177,31,1]]) {
                                ctx.beginPath()
                                for(let i=0;i<8;i++) {
                                    const a = i*Math.PI/4, d = i%2 ? r*.32 : r
                                    ctx.lineTo(x+d*Math.cos(a),y+d*Math.sin(a)*1.3)
                                }
                                ctx.fill()
                            }
                        }
                    }
                }

                GridLayout {
                    columns: 4
                    columnSpacing: 12
                    rowSpacing: 12

                    SessionActionButton {
                        id: sessionLock
                        focus: sessionRoot.visible
                        buttonIcon: "lock"
                        buttonText: Translation.tr("Lock")
                        onClicked: {
                            Session.lock();
                            sessionRoot.hide();
                        }
                        KeyNavigation.right: sessionSleep
                        KeyNavigation.down: sessionHibernate
                    }
                    SessionActionButton {
                        id: sessionSleep
                        buttonIcon: "dark_mode"
                        accent: "#d2b4ff"
                        buttonText: Translation.tr("Sleep")
                        onClicked: {
                            Session.suspend();
                            sessionRoot.hide();
                        }
                        KeyNavigation.left: sessionLock
                        KeyNavigation.right: sessionLogout
                        KeyNavigation.down: sessionShutdown
                    }
                    SessionActionButton {
                        id: sessionLogout
                        buttonIcon: "logout"
                        accent: "#ffc498"
                        buttonText: Translation.tr("Logout")
                        onClicked: {
                            Session.logout();
                            sessionRoot.hide();
                        }
                        KeyNavigation.left: sessionSleep
                        KeyNavigation.right: sessionTaskManager
                        KeyNavigation.down: sessionReboot
                    }
                    SessionActionButton {
                        id: sessionTaskManager
                        buttonIcon: "browse_activity"
                        accent: "#89dce8"
                        buttonText: Translation.tr("Task Manager")
                        onClicked: {
                            Session.launchTaskManager();
                            sessionRoot.hide();
                        }
                        KeyNavigation.left: sessionLogout
                        KeyNavigation.down: sessionFirmwareReboot
                    }

                    SessionActionButton {
                        id: sessionHibernate
                        buttonIcon: "downloading"
                        accent: "#92bfff"
                        buttonText: Translation.tr("Hibernate")
                        onClicked: {
                            Session.hibernate();
                            sessionRoot.hide();
                        }
                        KeyNavigation.up: sessionLock
                        KeyNavigation.right: sessionShutdown
                    }
                    SessionActionButton {
                        id: sessionShutdown
                        buttonIcon: "power_settings_new"
                        accent: "#ff9ead"
                        buttonText: Translation.tr("Shutdown")
                        onClicked: {
                            Session.poweroff();
                            sessionRoot.hide();
                        }
                        KeyNavigation.left: sessionHibernate
                        KeyNavigation.right: sessionReboot
                        KeyNavigation.up: sessionSleep
                    }
                    SessionActionButton {
                        id: sessionReboot
                        buttonIcon: "restart_alt"
                        accent: "#93e4c4"
                        buttonText: Translation.tr("Reboot")
                        onClicked: {
                            Session.reboot();
                            sessionRoot.hide();
                        }
                        KeyNavigation.left: sessionShutdown
                        KeyNavigation.right: sessionFirmwareReboot
                        KeyNavigation.up: sessionLogout
                    }
                    SessionActionButton {
                        id: sessionFirmwareReboot
                        caption: Translation.tr("Firmware")
                        buttonIcon: "settings_applications"
                        accent: "#c4c5e4"
                        buttonText: Translation.tr("Reboot to firmware settings")
                        onClicked: {
                            Session.rebootToFirmware();
                            sessionRoot.hide();
                        }
                        KeyNavigation.up: sessionTaskManager
                        KeyNavigation.left: sessionReboot
                    }
                }

                Row {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 3
                    spacing: 22
                    Repeater {
                        model: [["← ↑ ↓ →", Translation.tr("Navigate")], ["Enter", Translation.tr("Select")], ["Esc", Translation.tr("Cancel")]]
                        delegate: Row {
                            required property var modelData
                            spacing: 7
                            Rectangle {
                                width: keyText.implicitWidth + 14
                                height: 23
                                radius: 7
                                color: "#303246"
                                StyledText {
                                    id: keyText
                                    anchors.centerIn: parent
                                    text: modelData[0]
                                    font.pixelSize: 13
                                    color: "#d7daff"
                                }
                            }
                            StyledText {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData[1]
                                color: "#b7bad3"
                                font.pixelSize: 13
                            }
                        }
                    }
                }
            }

            ColumnLayout {
                anchors {
                    top: contentColumn.bottom
                    topMargin: 32
                    horizontalCenter: contentColumn.horizontalCenter
                }
                spacing: 10

                Loader {
                    Layout.alignment: Qt.AlignHCenter
                    active: SessionWarnings.downloadRunning
                    visible: active
                    sourceComponent: DescriptionLabel {
                        text: Translation.tr("There might be a download in progress. Check your Downloads folder.")
                        textColor: Appearance.m3colors.m3onErrorContainer
                        color: Appearance.m3colors.m3errorContainer
                    }
                }

                Loader {
                    Layout.alignment: Qt.AlignHCenter
                    active: SessionWarnings.packageManagerRunning
                    visible: active
                    sourceComponent: DescriptionLabel {
                        text: Translation.tr("Your package manager is running")
                        textColor: Appearance.m3colors.m3onErrorContainer
                        color: Appearance.m3colors.m3errorContainer
                    }
                }
            }
        }
    }

    component DescriptionLabel: Rectangle {
        id: descriptionLabel
        property string text
        property color textColor: Appearance.colors.colOnTooltip
        color: Appearance.colors.colTooltip
        clip: true
        radius: Appearance.rounding.normal
        implicitHeight: descriptionLabelText.implicitHeight + 10 * 2
        implicitWidth: descriptionLabelText.implicitWidth + 15 * 2

        Behavior on implicitWidth {
            animation: Appearance.animation.elementMove.numberAnimation.createObject(this)
        }

        StyledText {
            id: descriptionLabelText
            anchors.centerIn: parent
            color: descriptionLabel.textColor
            text: descriptionLabel.text
        }
    }

    IpcHandler {
        target: "session"

        function toggle(): void {
            GlobalStates.sessionOpen = !GlobalStates.sessionOpen;
        }

        function close(): void {
            GlobalStates.sessionOpen = false;
        }

        function open(): void {
            GlobalStates.sessionOpen = true;
        }
    }

    CompositorGlobalShortcut {
        name: "sessionToggle"
        description: "Toggles session screen on press"

        onPressed: {
            if (Config.options.bar.layouts.middleLayout.includes("dynamicIsland")) {
                GlobalStates.diSessionOpen = !GlobalStates.diSessionOpen;
            } else {
                GlobalStates.sessionOpen = !GlobalStates.sessionOpen;
            }
        }
    }

    CompositorGlobalShortcut {
        name: "sessionOpen"
        description: "Opens session screen on press"

        onPressed: {
            GlobalStates.sessionOpen = true;
        }
    }

    CompositorGlobalShortcut {
        name: "sessionClose"
        description: "Closes session screen on press"

        onPressed: {
            GlobalStates.sessionOpen = false;
        }
    }
}
