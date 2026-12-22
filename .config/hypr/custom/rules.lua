
-- Keep the translucent sidebars blurred without blurring their outer shadows.
hl.layer_rule({ match = { namespace = "quickshell:sidebar(Left|Right)" }, blur = true, ignore_alpha = 0.45 })

-- Keep Kitty tiled and ignore requests to start maximized or fullscreen.
hl.window_rule({ match = { class = "^kitty$" }, tile = true, suppress_event = "maximize fullscreen" })

-- ROG Control Center
hl.window_rule({
    match = { class = "^org[.]opengamingcollective[.]rog-control-center$", title = "^ROG Control$" },
    float = true,
    center = true,
    size = {"(monitor_w*0.65)", "(monitor_h*0.75)"},
    rounding = 24,
    border_size = 2,
    border_color = "rgba(c2c1ffff) rgba(f5b2e0ff) 45deg rgba(c2c1ff66)",
    opacity = "0.98 0.94",
})

hl.window_rule({ match = { class = "^[Ss]potify$" }, workspace = "special:special silent" })
