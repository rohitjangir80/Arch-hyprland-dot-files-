import qs.modules.common
import qs.modules.common.widgets
import qs.services
import qs.modules.jangir.sidebarRight.notifications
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
    color: Qt.alpha(Appearance.m3colors.m3primary, 0.085)
    border.color: Qt.alpha(Appearance.m3colors.m3primary, 0.14)

    NotificationList {
        anchors.fill: parent
        anchors.margins: 5
    }
}
