import qs.services
import qs.modules.common
import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.modules.jangir.onScreenDisplay

OsdValueIndicator {
    id: root
    property var focusedScreen: WM.compositor === "hyprland"
            ? Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
            : Quickshell.screens.find(s => s.name === WM.focusedMonitor?.name)
    property var brightnessMonitor: Brightness.getMonitorForScreen(focusedScreen)

    icon: Hyprsunset.temperatureActive ? "routine" : "light_mode"
    accent: Qt.tint(Appearance.colors.colTertiary, Appearance.m3colors.darkmode ? "#9affc469" : "#998a4900")
    onAccent: Appearance.colors.colOnTertiary
    rotateIcon: true
    scaleIcon: true
    name: Translation.tr("Brightness")
    value: root.brightnessMonitor?.brightness ?? 0.5
}