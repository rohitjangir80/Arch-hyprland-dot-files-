pragma Singleton

import qs
import QtQuick
import Quickshell
import qs.modules.common

Singleton {
    id: root

    readonly property bool matching: Config.options.background.widgets.matchWallpaperColors
    readonly property bool sampleNeeded: matching || Config.options.island.panelWallpaperColors || GlobalStates.settingsOpen
    readonly property string wallpaper: Config.options.background.wallpaperPath
    readonly property string artwork: /\.(mp4|webm|mkv|avi|mov)$/i.test(wallpaper)
        ? Config.options.background.thumbnailPath : wallpaper
    ColorQuantizer {
        id: sample
        source: root.sampleNeeded && root.artwork ? Qt.resolvedUrl(root.artwork) : ""
        depth: 4
        rescaleSize: 96
    }

    // Choose distinct hues from the wallpaper, keeping text legible on dark cards.
    readonly property var palette: matching ? wallpaperPalette : null
    readonly property var wallpaperPalette: {
        if (!sampleNeeded || !sample.colors.length) return null
        const tones = Array.from(sample.colors).filter(c => c.hslLightness > 0.06 && c.hslLightness < 0.95)
        const vivid = tones.filter(c => c.hslSaturation > 0.13)
        const main = vivid[0] ?? tones[0] ?? sample.colors[0]
        const hue = Math.max(0, main.hslHue)
        const distance = c => Math.min(Math.abs(c.hslHue - hue), 1 - Math.abs(c.hslHue - hue))
        const other = vivid.find(c => distance(c) > 0.09)
        const second = other ? other.hslHue : (hue + 0.085) % 1
        const sat = vivid.length ? Math.min(0.83, Math.max(0.48, main.hslSaturation + 0.18)) : 0.08
        return {
            primary: Qt.hsla(hue, sat, 0.78, 1),
            secondary: Qt.hsla(second, sat, 0.80, 1),
            third: Qt.hsla((hue + 0.94) % 1, sat * 0.9, 0.73, 1),
            base: Qt.hsla(hue, sat * 0.46, 0.13, 1),
            start: Qt.hsla(hue, sat * 0.61, 0.215, 1),
            end: Qt.hsla(second, sat * 0.54, 0.195, 1)
        }
    }

    readonly property var visualizerStyles: [
        { displayName: Translation.tr("Tide"), icon: "water", value: "tide" },
        { displayName: Translation.tr("Ridges"), icon: "landscape", value: "ridges" },
        { displayName: Translation.tr("Sunburst"), icon: "wb_sunny", value: "sunburst" },
        { displayName: Translation.tr("Mirror"), icon: "flip", value: "mirror" },
        { displayName: Translation.tr("Silk"), icon: "waves", value: "silk" },
        { displayName: Translation.tr("Skyline"), icon: "location_city", value: "skyline" },
        { displayName: Translation.tr("Fireflies"), icon: "auto_awesome", value: "fireflies" }
    ]
    readonly property string visualizerStyle: {
        const selected = Config.options.background.widgets.visualizer.style
        return visualizerStyles.some(option => option.value === selected) ? selected : "silk"
    }

    readonly property var catalog: [
        { key: "clock",       icon: "schedule",          name: Translation.tr("Clock") },
        { key: "weather",     icon: "partly_cloudy_day", name: Translation.tr("Weather") },
        { key: "calendar",    icon: "calendar_month",    name: Translation.tr("Calendar") },
        { key: "worldClock",  icon: "public",            name: Translation.tr("World Clock") },
        { key: "media",       icon: "music_note",        name: Translation.tr("Media") },
        { key: "visualizer",  icon: "graphic_eq",        name: Translation.tr("Visualizer") },
        { key: "resources",   icon: "monitor_heart",     name: Translation.tr("Resources") },
        { key: "gpu",         icon: "developer_board",   name: Translation.tr("GPU Usage") },
        { key: "userCard",    icon: "person",            name: Translation.tr("User Card") },
        { key: "todo",        icon: "add_task",          name: Translation.tr("To-Do") },
        { key: "notes",       icon: "note_stack_add",    name: Translation.tr("Notes") },
        { key: "timers",      icon: "timer",             name: Translation.tr("Timers") },
        { key: "images",      icon: "photo_library",     name: Translation.tr("Image Converter") },
        { key: "customImage", icon: "image",             name: Translation.tr("Custom Image") },
        { key: "imageCard",   icon: "photo_size_select_large", name: Translation.tr("Image Card") },
        { key: "sticker",     icon: "sticker",           name: Translation.tr("Sticker") }
    ]

    readonly property var hidden: Array.from(Config.options.background.widgets.menuHidden)
    readonly property var menuItems: catalog.filter(w => !hidden.includes(w.key))
    readonly property int enabledCount: catalog.filter(w => isEnabled(w.key)).length

    readonly property var styledKeys: ["clock", "media", "resources", "gpu", "userCard", "calendar", "visualizer"]

    function usesAurora(key) {
        const w = Config.options.background.widgets;
        return key === "clock" ? w.clock.style === "aurora" : w.auroraWidgets.includes(key);
    }

    function toggleAurora(key) {
        const w = Config.options.background.widgets;
        if (key === "clock") {
            if (usesAurora(key)) w.clock.style = w.previousClockStyle;
            else {
                w.previousClockStyle = w.clock.style;
                w.clock.style = "aurora";
            }
            return;
        }
        const next = Array.from(w.auroraWidgets).filter(k => k !== key);
        if (!usesAurora(key)) next.push(key);
        w.auroraWidgets = next;
    }

    function isEnabled(key) {
        return Config.options.background.widgets[key].enable;
    }

    function setEnabled(key, value) {
        Config.options.background.widgets[key].enable = value;
    }

    function isStarred(key) {
        return !hidden.includes(key);
    }

    function setStarred(key, starred) {
        if (isStarred(key) === starred) return;
        const next = hidden.filter(k => k !== key);
        if (!starred) next.push(key);
        Config.options.background.widgets.menuHidden = next;
    }

    function toggleStar(key) {
        setStarred(key, !isStarred(key));
    }
}
