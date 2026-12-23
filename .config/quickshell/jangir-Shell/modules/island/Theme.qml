pragma Singleton
import QtQuick
import qs.modules.common
import qs.services

QtObject {
    readonly property var preset: ({
        lagoon: { a: "#65e5cf", b: "#89b6ff", c: "#a7eaff", radius: 19, badge: 13, wash: 0.19 },
        rose: { a: "#ffacc7", b: "#ffc696", c: "#cbb4ff", radius: 28, badge: 24, wash: 0.16 },
        graphite: { a: "#e3e7ed", b: "#b7c1d1", c: "#f5f7fa", radius: 10, badge: 8, wash: 0.07 }
    })[Config.options.island.panelStyle] ?? null
    readonly property var wall: Config.options.island.panelWallpaperColors ? DesktopWidgets.wallpaperPalette : null
    readonly property var panelSkin: wall ? ({
        a: wall.primary, b: wall.secondary, c: wall.third,
        radius: preset?.radius ?? 21, badge: preset?.badge ?? 17, wash: preset?.wash ?? 0.16
    }) : preset
    readonly property color launcherAccent: preset?.a ?? edge
    readonly property color launcherEnd: preset?.b ?? tail
    readonly property color launcherInk: preset ? "#15202a" : on_primary
    readonly property color panelAccent: panelSkin ? panelSkin.a : edge
    readonly property color panelEnd: panelSkin ? panelSkin.b : tail
    readonly property color panelInk: panelSkin ? "#15202a" : on_primary
    readonly property color tile: panelSkin ? alpha(foreground, 0.085) : alpha(primary, 0.085)
    function controlAccent(i) {
        return panelSkin ? [panelSkin.a, panelSkin.b, panelSkin.c][Math.abs(i) % 3] : primary
    }
    readonly property string style: Config.options.island.style
    readonly property var finish: ({
        aurora_glass: { layout: "minimal_rail", start: "#55dfcc", end: "#b596ff", radius: 22 },
        ember: { layout: "orbital", start: "#ffb268", end: "#ff728a", radius: 15 },
        glacier: { layout: "prism_blade", start: "#72baff", end: "#9ce6ff", radius: 10 }
    })[style] ?? null
    readonly property color edge: finish ? finish.start : primary
    readonly property color tail: finish ? finish.end : palette.m3tertiary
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
