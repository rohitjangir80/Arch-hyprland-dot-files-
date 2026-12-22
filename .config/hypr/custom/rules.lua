
-- Keep the translucent sidebars blurred without blurring their outer shadows.
hl.layer_rule({ match = { namespace = "quickshell:sidebar(Left|Right)" }, blur = true, ignore_alpha = 0.45 })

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
hl.window_rule({match = {class = "^cache-panel$", title = "^Storage Cleanup$"}, float = true, center = true, rounding = 24, border_size = 2, border_color = "rgba(91dfceee) rgba(b7a5ffee) 45deg rgba(928bb777)"})
