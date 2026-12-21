
-- Keep the translucent sidebars blurred without blurring their outer shadows.
hl.layer_rule({ match = { namespace = "quickshell:sidebar(Left|Right)" }, blur = true, ignore_alpha = 0.45 })
