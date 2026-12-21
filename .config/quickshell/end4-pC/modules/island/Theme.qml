pragma Singleton
import QtQuick
import qs.modules.common

QtObject {
    readonly property QtObject palette: Appearance.m3colors
    readonly property color primary: palette.m3primary
    readonly property color accent: primary
    readonly property color secondary: palette.m3secondary
    readonly property color background: palette.m3background
    readonly property color surface: palette.m3surface
    readonly property color foreground: palette.m3onSurface
    readonly property color muted: palette.m3onSurfaceVariant
    readonly property color error: palette.m3error
    readonly property color on_primary: palette.m3onPrimary
    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a)
    }

    function mix(c1, c2, ratio) {
        var t = Math.max(0.0, Math.min(1.0, ratio))
        return Qt.rgba(
            c1.r + (c2.r - c1.r) * t,
            c1.g + (c2.g - c1.g) * t,
            c1.b + (c2.b - c1.b) * t,
            c1.a + (c2.a - c1.a) * t
        )
    }
}
