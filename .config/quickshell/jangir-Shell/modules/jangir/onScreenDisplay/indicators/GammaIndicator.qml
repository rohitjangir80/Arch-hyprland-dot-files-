import qs.services
import QtQuick
import Quickshell
import qs.modules.jangir.onScreenDisplay

OsdValueIndicator {
    id: rotateIcon

    surfaceOpacity: 1
    icon: "wb_twilight"
    name: Translation.tr("Gamma")
    from: Hyprsunset.gammaLowerLimit / 100
    value: Hyprsunset.gamma / 100 ?? 0.5
}
