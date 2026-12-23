import QtQuick
import Quickshell

import qs
import qs.modules.common
import qs.modules.jangir.background
import qs.modules.jangir.bar
import qs.modules.jangir.dock
import qs.modules.jangir.equalizer
import qs.modules.jangir.lock
import qs.modules.jangir.mediaControls
import qs.modules.jangir.notificationPopup
import qs.modules.jangir.onScreenDisplay
import qs.modules.jangir.onScreenKeyboard
import qs.modules.jangir.overview
import qs.modules.jangir.polkit
import qs.modules.jangir.settings
import qs.modules.jangir.regionSelector
import qs.modules.jangir.screenCorners
import qs.modules.jangir.screenTranslator
import qs.modules.jangir.sessionScreen
import qs.modules.jangir.sidebarLeft
import qs.modules.jangir.sidebarRight
import qs.modules.jangir.overlay
import qs.modules.jangir.verticalBar
import qs.modules.jangir.wallpaperSelector
import qs.modules.jangir.desktopMenu
import qs.modules.jangir.dropover
import qs.modules.jangir.frame

Scope {
    PanelLoader { component: Background {} }
    PanelLoader { extraCondition: Config.options.dock.enable; component: Dock {} }

    PanelLoader { component: Lock {} }
    PanelLoader { component: MediaControls {} }
    PanelLoader { component: NotificationPopup {} }
    PanelLoader { component: OnScreenDisplay {} }
    PanelLoader { component: OnScreenKeyboard {} }
    PanelLoader { component: Overlay {} }
    PanelLoader { component: Overview {} }
    PanelLoader { component: Polkit {} }
    PanelLoader { component: RegionSelector {} }
    PanelLoader { component: ScreenCorners {} }
    PanelLoader { component: ScreenTranslator {} }
    PanelLoader { component: SessionScreen {} }
    PanelLoader { component: SidebarLeft {} }
    PanelLoader { component: SidebarRight {} }
    PanelLoader { component: WallpaperSelector {} }
    PanelLoader { component: Settings {} }
    PanelLoader { component: DesktopMenu {} }
    PanelLoader { extraCondition: GlobalStates.dropShelfOpen; component: DropShelfPanel {} }
    PanelLoader { component: NiriBackdrop {} }
    PanelLoader { component: ScreenFrame {} }
}
