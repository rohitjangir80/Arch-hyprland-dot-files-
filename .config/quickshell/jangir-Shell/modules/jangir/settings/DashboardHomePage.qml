import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import Qt5Compat.GraphicalEffects
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions

Item {
    id: root

    required property Item pager
    property int staggerMs: 45

    property date viewMonth: new Date(DateTime.clock.date.getFullYear(), DateTime.clock.date.getMonth(), 1)
    readonly property int firstDay: Qt.locale().firstDayOfWeek % 7
    readonly property string displayName: Config.options.profile.displayName || SystemInfo.username
    readonly property string avatarPath: Config.options.profile.avatarPath !== "" && Config.options.profile.avatarPicture !== ""
        ? Config.options.profile.avatarPicture
        : `${FileUtils.trimFileProtocol(Directories.home)}/.face`
    readonly property bool typing: flip.showBack

    readonly property string greeting: {
        const h = DateTime.clock.date.getHours();
        if (h < 6) return Translation.tr("Good night");
        if (h < 12) return Translation.tr("Good morning");
        if (h < 19) return Translation.tr("Good afternoon");
        return Translation.tr("Good evening");
    }

    property date now: new Date()
    property date selectedDate: new Date()
    readonly property int daysInViewMonth: new Date(viewMonth.getFullYear(), viewMonth.getMonth() + 1, 0).getDate()
    readonly property int viewOffset: (viewMonth.getDay() - firstDay + 7) % 7
    readonly property int calendarRows: Math.ceil((viewOffset + daysInViewMonth) / 7)
    readonly property bool viewingCurrentMonth: viewMonth.getFullYear() === now.getFullYear() && viewMonth.getMonth() === now.getMonth()

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    function expandPath(raw) {
        const path = String(raw ?? "").trim();
        const home = FileUtils.trimFileProtocol(Directories.home).replace(/\/$/, "");
        if (path === "") return "";
        if (path === "~") return home;
        if (path.startsWith("~/")) return home + path.slice(1);
        if (path.startsWith("/")) return path;
        if (path.startsWith("home/")) return "/" + path;
        return home + "/" + path;
    }

    readonly property string avatarFolder: expandPath(Config.options.profile.avatarPath)

    FolderListModel {
        id: avatarFolderModel
        folder: root.avatarFolder !== "" ? Qt.resolvedUrl(root.avatarFolder) : ""
        showDirs: false
        nameFilters: ["*.png", "*.svg", "*.jpg", "*.jpeg", "*.webp", "*.PNG", "*.JPG", "*.JPEG", "*.WEBP"]
    }

    function shiftMonth(delta) {
        viewMonth = new Date(viewMonth.getFullYear(), viewMonth.getMonth() + delta, 1);
    }

    function sameDay(a, b) {
        return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
    }

    Component.onCompleted: {
        ResourceUsage.consumers++;
        if (SystemInfo.cpu === "") SystemInfo.refresh();
    }
    Component.onDestruction: ResourceUsage.consumers--

    component InfoTile: RowLayout {
        id: tile
        property string icon: ""
        property string label: ""
        property string value: ""
        property color accent: Appearance.colors.colPrimaryContainer
        property color onAccent: Appearance.colors.colOnPrimaryContainer
        spacing: 8

        Rectangle {
            implicitWidth: 30
            implicitHeight: 30
            radius: 10
            color: tile.accent

            MaterialSymbol {
                anchors.centerIn: parent
                text: tile.icon
                iconSize: 18
                fill: 1
                color: tile.onAccent
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            StyledText {
                text: tile.label
                font.pixelSize: 10
                color: Appearance.colors.colSubtext
            }
            StyledText {
                Layout.fillWidth: true
                text: tile.value || "–"
                font.pixelSize: Appearance.font.pixelSize.smaller
                font.weight: Font.Medium
                color: Appearance.colors.colOnLayer1
                elide: Text.ElideRight
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 24

            ColumnLayout {
                spacing: 0

                StyledText {
                    text: root.greeting + ", " + root.displayName
                    font.pixelSize: Appearance.font.pixelSize.larger
                    color: Appearance.colors.colSubtext
                }

                StyledText {
                    text: Translation.tr("Uptime") + "  " + DateTime.uptime
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    color: Appearance.colors.colOnLayer0
                }
            }

            Item { Layout.fillWidth: true }

            Repeater {
                model: [
                    { ratio: ResourceUsage.cpuUsage, icon: "memory", accent: Appearance.colors.colPrimary, label: ResourceUsage.cpuTemp > 0 ? `CPU · ${Math.round(ResourceUsage.cpuTemp)}°C` : "CPU", show: true },
                    { ratio: ResourceUsage.memoryUsedPercentage, icon: "developer_board", accent: Appearance.colors.colTertiary, label: `RAM · ${ResourceUsage.kbToGbString(ResourceUsage.memoryUsed)}`, show: true },
                    { ratio: ResourceUsage.diskUsedPercentage, icon: "hard_drive", accent: Appearance.colors.colSecondary, label: `${Translation.tr("Disk")} · ${ResourceUsage.kbToGbString(ResourceUsage.diskUsed)}`, show: true },
                    { ratio: Battery.percentage, icon: Battery.isCharging ? "battery_charging_full" : "battery_full", accent: Battery.isLow && !Battery.isCharging ? Appearance.colors.colError : Appearance.colors.colPrimary, label: Battery.isCharging ? Translation.tr("Charging") : Translation.tr("Battery"), show: Battery.available }
                ]

                delegate: RowLayout {
                    required property var modelData
                    visible: modelData.show
                    spacing: 8

                    Item {
                        implicitWidth: 48
                        implicitHeight: 48

                        CircularProgress {
                            anchors.fill: parent
                            implicitSize: 48
                            lineWidth: 5
                            value: modelData.ratio
                            colPrimary: modelData.accent
                            colSecondary: Appearance.colors.colSecondaryContainer
                        }

                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: modelData.icon
                            iconSize: 20
                            fill: 1
                            color: modelData.accent
                        }
                    }

                    ColumnLayout {
                        spacing: 0

                        StyledText {
                            text: Math.round(modelData.ratio * 100) + "%"
                            font.pixelSize: 30
                            font.weight: Font.Light
                            color: Appearance.colors.colOnLayer0
                        }
                        StyledText {
                            text: modelData.label
                            font.pixelSize: Appearance.font.pixelSize.smaller
                            color: Appearance.colors.colSubtext
                        }
                    }
                }
            }
        }

        RowLayout {
            id: homeGrid
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            ColumnLayout {
                Layout.fillHeight: true
                Layout.preferredWidth: (homeGrid.width - 24) / 3
                spacing: 12

                DashboardCard {
                    id: userCard
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 100
                    tint: Qt.tint(Appearance.colors.colPrimaryContainer, "#29957bfa")
                    pager: root.pager
                    staggerMs: root.staggerMs
                    animIndex: 0
                    travelX: -300
                    travelY: 0

                    Item {
                        anchors.fill: parent
                        layer.enabled: true
                        layer.effect: OpacityMask {
                            maskSource: Rectangle {
                                width: userCard.width
                                height: userCard.height
                                radius: userCard.cardRadius
                            }
                        }

                        FlipCard {
                            id: flip
                            anchors.fill: parent
                            property bool showBack: false
                            onFlipped: showBack = !showBack

                            Item {
                                id: front
                                anchors.fill: parent
                                visible: !flip.showBack

                        Image {
                            id: avatarImage
                            anchors.fill: parent
                            source: `file://${root.avatarPath}`
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: false
                            sourceSize: Qt.size(userCard.width * 2, userCard.height * 2)
                            visible: status === Image.Ready
                        }

                        MaterialSymbol {
                            anchors.centerIn: parent
                            visible: avatarImage.status !== Image.Ready
                            text: "account_circle"
                            fill: 1
                            iconSize: 120
                            color: Appearance.colors.colOnPrimaryContainer
                        }

                        Item {
                            id: blurStrip
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: parent.height * 0.5
                            visible: avatarImage.status === Image.Ready
                            layer.enabled: true
                            layer.effect: OpacityMask {
                                maskSource: Rectangle {
                                    width: blurStrip.width
                                    height: blurStrip.height
                                    gradient: Gradient {
                                        GradientStop { position: 0; color: "transparent" }
                                        GradientStop { position: 0.6; color: "#ffffff" }
                                        GradientStop { position: 1; color: "#ffffff" }
                                    }
                                }
                            }

                            ShaderEffectSource {
                                id: blurStripSource
                                sourceItem: avatarImage
                                sourceRect: Qt.rect(0, avatarImage.height - blurStrip.height, blurStrip.width, blurStrip.height)
                                visible: false
                            }

                            FastBlur {
                                anchors.fill: parent
                                source: blurStripSource
                                radius: 40
                            }

                            Rectangle {
                                anchors.fill: parent
                                gradient: Gradient {
                                    GradientStop { position: 0; color: "transparent" }
                                    GradientStop { position: 1; color: Qt.rgba(0, 0, 0, 0.4) }
                                }
                            }
                        }

                        ColumnLayout {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.margins: 16
                            spacing: 4

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignBottom
                                spacing: 14

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignBottom
                                    spacing: 2

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 6

                                        StyledText {
                                            Layout.fillWidth: false
                                            Layout.maximumWidth: parent.width - Appearance.font.pixelSize.huge - parent.spacing
                                            text: root.displayName
                                            font.pixelSize: Appearance.font.pixelSize.huge
                                            font.weight: Font.DemiBold
                                            color: "white"
                                            elide: Text.ElideRight
                                        }
                                        MaterialSymbol {
                                            Layout.alignment: Qt.AlignVCenter
                                            text: "verified"
                                            fill: 1
                                            iconSize: Appearance.font.pixelSize.larger
                                            color: "white"
                                        }
                                        Item { Layout.fillWidth: true }
                                    }
                                    StyledText {
                                        Layout.fillWidth: true
                                        visible: userCard.height >= 150
                                        text: `${SystemInfo.username}@${SystemInfo.hostname}`
                                        font.pixelSize: Appearance.font.pixelSize.small
                                        color: Qt.rgba(1, 1, 1, 0.75)
                                        elide: Text.ElideRight
                                    }
                                }

                                RippleButton {
                                    implicitWidth: editRow.implicitWidth + 40
                                    implicitHeight: 38
                                    buttonRadius: 19
                                    colBackground: Appearance.colors.colPrimary
                                    colBackgroundHover: Appearance.colors.colPrimaryHover
                                    colRipple: Qt.rgba(0, 0, 0, 0.15)
                                    downAction: () => Qt.callLater(() => flip.flip())
                                    contentItem: Item {
                                        RowLayout {
                                            id: editRow
                                            anchors.centerIn: parent
                                            spacing: 6
                                            StyledText {
                                                text: Translation.tr("Edit")
                                                font.pixelSize: Appearance.font.pixelSize.normal
                                                font.weight: Font.Medium
                                                color: Appearance.colors.colOnPrimary
                                            }
                                            MaterialSymbol {
                                                text: "edit"
                                                iconSize: Appearance.font.pixelSize.larger
                                                color: Appearance.colors.colOnPrimary
                                            }
                                        }
                                    }
                                }
                            }
                        }
                            }

                            Item {
                                id: back
                                anchors.fill: parent
                                visible: flip.showBack

                                Rectangle {
                                    anchors.fill: parent
                                    color: Appearance.colors.colSecondaryContainer
                                }

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 14
                                    spacing: 8

                                    RowLayout {
                                        Layout.fillWidth: true

                                        StyledText {
                                            Layout.fillWidth: true
                                            text: Translation.tr("Profile")
                                            font.pixelSize: Appearance.font.pixelSize.larger
                                            font.weight: Font.DemiBold
                                            color: Appearance.colors.colOnSecondaryContainer
                                        }

                                        RippleButton {
                                            implicitWidth: 36
                                            implicitHeight: 36
                                            buttonRadius: 18
                                            colBackground: Appearance.colors.colPrimary
                                            colBackgroundHover: Appearance.colors.colPrimaryHover
                                            downAction: () => Qt.callLater(() => flip.flip())
                                            contentItem: Item {
                                                MaterialSymbol {
                                                    anchors.centerIn: parent
                                                    text: "check"
                                                    iconSize: 20
                                                    color: Appearance.colors.colOnPrimary
                                                }
                                            }
                                        }
                                    }

                                    Repeater {
                                        model: [
                                            { id: "name", icon: "badge", placeholder: SystemInfo.username },
                                            { id: "folder", icon: "folder_open", placeholder: Translation.tr("Avatar folder, e.g. ~/Pictures/avatars") }
                                        ]

                                        delegate: Rectangle {
                                            id: fieldBox
                                            required property var modelData

                                            Layout.fillWidth: true
                                            implicitHeight: 38
                                            radius: 19
                                            color: Qt.rgba(1, 1, 1, 0.1)
                                            border.width: fieldInput.activeFocus ? 2 : 0
                                            border.color: Appearance.colors.colPrimary

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 12
                                                anchors.rightMargin: 12
                                                spacing: 8

                                                MaterialSymbol {
                                                    text: fieldBox.modelData.icon
                                                    iconSize: 18
                                                    color: Appearance.colors.colOnSecondaryContainer
                                                }

                                                TextInput {
                                                    id: fieldInput
                                                    Layout.fillWidth: true
                                                    Layout.fillHeight: true
                                                    verticalAlignment: TextInput.AlignVCenter
                                                    clip: true
                                                    font.pixelSize: Appearance.font.pixelSize.small
                                                    font.family: Appearance.font.family.main
                                                    color: Appearance.colors.colOnSecondaryContainer
                                                    selectionColor: Appearance.colors.colPrimary
                                                    text: fieldBox.modelData.id === "name" ? Config.options.profile.displayName : Config.options.profile.avatarPath
                                                    onTextEdited: saveTimer.restart()
                                                    Keys.onEscapePressed: {
                                                        focus = false;
                                                        root.pager.forceActiveFocus();
                                                    }

                                                    Timer {
                                                        id: saveTimer
                                                        interval: 800
                                                        onTriggered: {
                                                            if (fieldBox.modelData.id === "name") {
                                                                Config.options.profile.displayName = fieldInput.text;
                                                            } else {
                                                                const expanded = root.expandPath(fieldInput.text);
                                                                Config.options.profile.avatarPath = expanded;
                                                            }
                                                        }
                                                    }

                                                    StyledText {
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        visible: fieldInput.text === "" && !fieldInput.activeFocus
                                                        text: fieldBox.modelData.placeholder
                                                        font.pixelSize: Appearance.font.pixelSize.small
                                                        color: Appearance.colors.colOnSecondaryContainer
                                                        opacity: 0.5
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    Item {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true

                                    Flickable {
                                        id: homeAvatars
                                        anchors.fill: parent
                                        clip: true
                                        contentWidth: width
                                        contentHeight: avatarFlow.implicitHeight
                                        boundsBehavior: Flickable.StopAtBounds

                                        TouchpadScrollArea { flickable: homeAvatars }

                                        Flow {
                                            id: avatarFlow
                                            width: parent.width
                                            spacing: 8

                                            Repeater {
                                                model: avatarFolderModel

                                                delegate: Item {
                                                    id: avatarCell
                                                    required property string fileName
                                                    required property url filePath

                                                    readonly property string cleanPath: FileUtils.trimFileProtocol(filePath.toString())
                                                    readonly property bool selected: cleanPath === Config.options.profile.avatarPicture

                                                    width: 58
                                                    height: 58

                                                    Rectangle {
                                                        anchors.fill: parent
                                                        radius: avatarCell.selected ? Appearance.rounding.normal : width / 2
                                                        color: "transparent"
                                                        border.width: avatarCell.selected ? 3 : 0
                                                        border.color: Appearance.colors.colPrimary

                                                        Behavior on radius {
                                                            NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                                                        }
                                                    }

                                                    Image {
                                                        id: cellImage
                                                        anchors.centerIn: parent
                                                        width: 48
                                                        height: 48
                                                        source: avatarCell.filePath
                                                        fillMode: Image.PreserveAspectCrop
                                                        asynchronous: true
                                                        cache: true
                                                        sourceSize: Qt.size(96, 96)
                                                        layer.enabled: true
                                                        layer.effect: OpacityMask {
                                                            maskSource: Rectangle {
                                                                width: cellImage.width
                                                                height: cellImage.height
                                                                radius: avatarCell.selected ? Appearance.rounding.normal - 3 : width / 2
                                                            }
                                                        }
                                                    }

                                                    MouseArea {
                                                        anchors.fill: parent
                                                        cursorShape: Qt.PointingHandCursor
                                                        onClicked: {
                                                            const path = avatarCell.cleanPath;
                                                            Qt.callLater(() => { Config.options.profile.avatarPicture = path; });
                                                        }
                                                    }
                                                }
                                            }
                                        }

                                    }
                                        StyledText {
                                            anchors.centerIn: parent
                                            visible: avatarFolderModel.count === 0
                                            width: parent.width - 20
                                            horizontalAlignment: Text.AlignHCenter
                                            wrapMode: Text.WordWrap
                                            text: Translation.tr("Set a folder with images to pick your avatar")
                                            font.pixelSize: Appearance.font.pixelSize.small
                                            color: Appearance.colors.colOnSecondaryContainer
                                            opacity: 0.6
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                DashboardCard {
                    Layout.fillWidth: true
                    Layout.fillHeight: false
                    Layout.preferredHeight: infoGrid.implicitHeight + 24
                    Layout.maximumHeight: infoGrid.implicitHeight + 24
                    tint: Appearance.colors.colLayer1
                    pager: root.pager
                    staggerMs: root.staggerMs
                    animIndex: 1
                    travelX: -300
                    travelY: 200

                    GridLayout {
                        id: infoGrid
                        anchors.fill: parent
                        anchors.margins: 12
                        columns: 2
                        rowSpacing: 6
                        columnSpacing: 10

                        InfoTile {
                            Layout.fillWidth: true
                            Layout.columnSpan: 2
                            icon: "memory"
                            label: "CPU"
                            value: SystemInfo.cpu
                            accent: Appearance.colors.colTertiaryContainer
                            onAccent: Appearance.colors.colOnTertiaryContainer
                        }
                        InfoTile {
                            Layout.fillWidth: true
                            Layout.columnSpan: 2
                            icon: "videocam"
                            label: "GPU"
                            value: SystemInfo.gpu
                            accent: Appearance.colors.colTertiaryContainer
                            onAccent: Appearance.colors.colOnTertiaryContainer
                        }
                        InfoTile {
                            Layout.fillWidth: true
                            icon: "deployed_code"
                            label: Translation.tr("Kernel")
                            value: SystemInfo.kernelVersion
                            accent: Appearance.colors.colSecondaryContainer
                            onAccent: Appearance.colors.colOnSecondaryContainer
                        }
                        InfoTile {
                            Layout.fillWidth: true
                            icon: "terminal"
                            label: Translation.tr("Shell")
                            value: SystemInfo.shell
                            accent: Appearance.colors.colSecondaryContainer
                            onAccent: Appearance.colors.colOnSecondaryContainer
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.fillHeight: true
                Layout.preferredWidth: (homeGrid.width - 24) / 3
                spacing: 12

                DashboardCard {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    tint: Appearance.colors.colLayer1
                    pager: root.pager
                    staggerMs: root.staggerMs
                    animIndex: 2
                    travelX: 0
                    travelY: 260

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            ColumnLayout {
                                spacing: 0

                                StyledText {
                                    text: Translation.tr("Selected date")
                                    font.pixelSize: Appearance.font.pixelSize.smaller
                                    color: Appearance.colors.colSubtext
                                }
                                StyledText {
                                    text: Qt.locale().toString(root.selectedDate, "ddd, d MMM")
                                    font.pixelSize: 28
                                    font.weight: Font.Medium
                                    color: Appearance.colors.colOnLayer1
                                }
                            }

                            Item { Layout.fillWidth: true }

                            RippleButton {
                                visible: !root.viewingCurrentMonth || !root.sameDay(root.selectedDate, root.now)
                                implicitHeight: 34
                                horizontalPadding: 16
                                buttonRadius: 17
                                colBackground: Appearance.colors.colPrimaryContainer
                                colBackgroundHover: Appearance.colors.colPrimaryContainer
                                downAction: () => {
                                    root.viewMonth = new Date(root.now.getFullYear(), root.now.getMonth(), 1);
                                    root.selectedDate = new Date();
                                }
                                contentItem: RowLayout {
                                    spacing: 6
                                    MaterialSymbol {
                                        text: "today"
                                        iconSize: 18
                                        color: Appearance.colors.colOnPrimaryContainer
                                    }
                                    StyledText {
                                        text: Translation.tr("Today")
                                        color: Appearance.colors.colOnPrimaryContainer
                                    }
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 1
                            color: Appearance.colors.colOutlineVariant
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            StyledText {
                                Layout.fillWidth: true
                                text: Qt.locale().toString(root.viewMonth, "MMMM yyyy")
                                font.pixelSize: Appearance.font.pixelSize.larger
                                font.weight: Font.Medium
                                color: Appearance.colors.colOnLayer1
                            }

                            Repeater {
                                model: [{ icon: "chevron_left", delta: -1 }, { icon: "chevron_right", delta: 1 }]

                                delegate: RippleButton {
                                    required property var modelData

                                    implicitWidth: 36
                                    implicitHeight: 36
                                    buttonRadius: 18
                                    colBackground: "transparent"
                                    colBackgroundHover: Appearance.colors.colLayer1Hover
                                    colRipple: Appearance.colors.colLayer1Active
                                    downAction: () => root.shiftMonth(modelData.delta)
                                    contentItem: Item {
                                        MaterialSymbol {
                                            anchors.centerIn: parent
                                            text: modelData.icon
                                            iconSize: 22
                                            color: Appearance.colors.colOnLayer1
                                        }
                                    }
                                }
                            }
                        }

                        GridLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.topMargin: 4
                            Layout.bottomMargin: 4
                            columns: 7
                            rowSpacing: 4
                            columnSpacing: 2

                            Repeater {
                                model: 7

                                delegate: StyledText {
                                    required property int index
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignHCenter
                                    text: Qt.locale().dayName((root.firstDay + index) % 7, Locale.ShortFormat).charAt(0).toUpperCase()
                                    font.pixelSize: Appearance.font.pixelSize.small
                                    font.weight: Font.Medium
                                    color: Appearance.colors.colSubtext
                                }
                            }

                            Repeater {
                                model: root.calendarRows * 7

                                delegate: Item {
                                    id: dayCell
                                    required property int index

                                    readonly property date cellDate: new Date(root.viewMonth.getFullYear(), root.viewMonth.getMonth(), 1 - root.viewOffset + index)
                                    readonly property bool inMonth: cellDate.getMonth() === root.viewMonth.getMonth()
                                    readonly property bool isToday: root.sameDay(cellDate, root.now)
                                    readonly property bool isSelected: root.sameDay(cellDate, root.selectedDate)
                                    readonly property bool isWeekend: cellDate.getDay() === 0 || cellDate.getDay() === 6

                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    Layout.preferredHeight: 1

                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: Math.min(parent.width, parent.height, 38)
                                        height: width
                                        radius: width / 2
                                        visible: dayCell.inMonth
                                        color: dayCell.isSelected ? Appearance.colors.colPrimary
                                            : dayMouse.containsMouse ? Appearance.colors.colLayer1Hover
                                            : "transparent"
                                        border.width: dayCell.isToday && !dayCell.isSelected ? 1.5 : 0
                                        border.color: Appearance.colors.colPrimary

                                        Behavior on color {
                                            ColorAnimation { duration: 150 }
                                        }

                                        StyledText {
                                            anchors.centerIn: parent
                                            text: dayCell.cellDate.getDate()
                                            font.pixelSize: Appearance.font.pixelSize.small
                                            font.weight: dayCell.isSelected || dayCell.isToday ? Font.Bold : Font.Normal
                                            color: dayCell.isSelected ? Appearance.colors.colOnPrimary
                                                : dayCell.isToday ? Appearance.colors.colPrimary
                                                : dayCell.isWeekend ? Appearance.colors.colTertiary
                                                : Appearance.colors.colOnLayer1
                                        }
                                    }

                                    MouseArea {
                                        id: dayMouse
                                        anchors.fill: parent
                                        enabled: dayCell.inMonth
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.selectedDate = dayCell.cellDate
                                    }
                                }
                            }
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.fillHeight: true
                Layout.preferredWidth: (homeGrid.width - 24) / 3
                spacing: 12

                DashboardCard {
                    id: clockCard
                    Layout.preferredHeight: 208
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 180
                    tint: Qt.tint(Appearance.colors.colPrimaryContainer, "#2779c8f4")
                    pager: root.pager
                    staggerMs: root.staggerMs
                    animIndex: 3
                    travelX: 300
                    travelY: -120

                    Item {
                        anchors.fill: parent
                        layer.enabled: true
                        layer.effect: OpacityMask {
                            maskSource: Rectangle {
                                width: clockCard.width
                                height: clockCard.height
                                radius: clockCard.cardRadius
                            }
                        }

                        Rectangle {
                            anchors.fill: parent
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: "#1b708bff" }
                                GradientStop { position: 1; color: "#30fa9fcd" }
                            }
                        }
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 3
                            StyledText {
                                text: Qt.locale().toString(DateTime.clock.date, "dddd, MMM d")
                                color: Appearance.colors.colOnPrimaryContainer
                                font.weight: Font.Medium
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                spacing: 6
                                StyledText {
                                    text: Qt.formatTime(DateTime.clock.date, DateTime.use12HourFormat ? "h:mm AP" : "HH:mm").split(" ")[0]
                                    font.pixelSize: Math.min(56, clockCard.height * 0.27, clockCard.width * 0.15)
                                    font.weight: Font.Medium
                                    color: Appearance.colors.colOnPrimaryContainer
                                }
                                StyledText {
                                    visible: DateTime.use12HourFormat
                                    text: Qt.locale().toString(DateTime.clock.date, "AP")
                                    font.pixelSize: 14
                                    color: Appearance.colors.colOnPrimaryContainer
                                }
                                Item { Layout.fillWidth: true }
                                Rectangle {
                                    implicitWidth: Math.min(58, clockCard.width * 0.17)
                                    implicitHeight: implicitWidth
                                    radius: width/2
                                    color: Qt.alpha(Appearance.colors.colOnPrimaryContainer, 0.11)
                                    MaterialSymbol {
                                        anchors.centerIn: parent
                                        text: Icons.getWeatherIcon(Weather.data.wCode) || "cloud"
                                        iconSize: parent.width * 0.59
                                        fill: 1
                                        color: Appearance.m3colors.darkmode ? "#ffda98" : "#8a4b00"
                                    }
                                }
                            }
                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 1
                                color: Qt.alpha(Appearance.colors.colOnPrimaryContainer, 0.18)
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Layout.topMargin: 5
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0
                                    StyledText {
                                        Layout.fillWidth: true
                                        elide: Text.ElideRight
                                        text: Weather.data.city
                                        font.weight: Font.DemiBold
                                        color: Appearance.colors.colOnPrimaryContainer
                                    }
                                    StyledText {
                                        Layout.fillWidth: true
                                        elide: Text.ElideRight
                                        text: Weather.data.description
                                        font.pixelSize: 12
                                        opacity: 0.8
                                        color: Appearance.colors.colOnPrimaryContainer
                                    }
                                }
                                StyledText {
                                    text: Weather.data.temp || "--"
                                    font.pixelSize: 24
                                    font.weight: Font.DemiBold
                                    color: Appearance.colors.colOnPrimaryContainer
                                }
                            }
                        }
                    }
                }

                DashboardCard {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredHeight: 290
                    Layout.minimumHeight: 217
                    pager: root.pager
                    staggerMs: root.staggerMs
                    animIndex: 4
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 6
                        StyledText {
                            text: Translation.tr("Quick access")
                            color: Appearance.colors.colOnLayer1
                            font.pixelSize: 17
                            font.weight: Font.DemiBold
                            Layout.bottomMargin: 4
                        }
                        Repeater {
                            model: [
                                { label: Translation.tr("Island animation"), query: "Island animation", icon: "animation" },
                                { label: Translation.tr("Desktop widgets"), query: "Desktop widgets", icon: "widgets" },
                                { label: Translation.tr("Color scheme"), query: "Color scheme", icon: "palette" },
                                { label: Translation.tr("Cursor size"), query: "Cursor size", icon: "ads_click" }
                            ]
                            delegate: Rectangle {
                                id: quick
                                required property var modelData
                                Layout.fillWidth: true; Layout.fillHeight: true
                                radius: 13
                                color: Qt.alpha(root.pager.accent, pointer.hovered ? 0.18 : 0.07)
                                HoverHandler { id: pointer; cursorShape: Qt.PointingHandCursor }
                                TapHandler { onTapped: root.pager.findSetting(quick.modelData.query) }
                                RowLayout {
                                    anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 10
                                    spacing: 9
                                    MaterialSymbol { text: quick.modelData.icon; color: root.pager.accent; iconSize: 19 }
                                    StyledText {
                                        Layout.fillWidth: true
                                        text: quick.modelData.label
                                        color: Appearance.colors.colOnLayer1
                                        elide: Text.ElideRight
                                        font.pixelSize: 14
                                    }
                                    MaterialSymbol { text: "arrow_outward"; color: Appearance.colors.colSubtext; iconSize: 16 }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
