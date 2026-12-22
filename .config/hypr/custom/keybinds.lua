hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"} )

hl.bind("SUPER + ALT + T", hl.dsp.exec_cmd("qs -c end4-pC ipc call island screentime || qs -c screentime ipc call panel toggle"), {description = "Open screen time"})
hl.bind("SUPER + ALT + E", hl.dsp.exec_cmd("qs -c end4-pC ipc call equalizer toggle"), {description = "Toggle equalizer"})

hl.bind("SUPER + Escape", hl.dsp.exec_cmd("qs -c end4-pC ipc call session toggle"), { description = "Shell: Toggle full session menu" })
