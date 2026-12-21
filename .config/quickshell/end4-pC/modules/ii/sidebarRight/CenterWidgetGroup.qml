import qs.modules.common
import qs.modules.common.widgets
import qs.services
import qs.modules.ii.sidebarRight.notifications
import Qt5Compat.GraphicalEffects
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    WindowGlass {
        anchors.fill: parent
        glassEnabled: (parent?.color.a ?? 0) > 0
        cardRadius: parent?.radius ?? 0
        tint: parent?.color ?? 'transparent'
    }
    radius: 18
    color: Appearance.m3colors.darkmode ? "#a644474f" : "#bcffffff"
    border.color: Appearance.m3colors.darkmode ? "#32ffffff" : "#19000000"

    NotificationList {
        anchors.fill: parent
        anchors.margins: 5
    }
}
