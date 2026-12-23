hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"} )

hl.bind("SUPER + ALT + T", hl.dsp.exec_cmd("qs -c jangir-Shell ipc call island screentime || qs -c screentime ipc call panel toggle"), {description = "Open screen time"})
hl.bind("SUPER + ALT + E", hl.dsp.exec_cmd("qs -c jangir-Shell ipc call equalizer toggle"), {description = "Toggle equalizer"})

hl.bind("SUPER + Escape", hl.dsp.exec_cmd("qs -c jangir-Shell ipc call session toggle"), { description = "Shell: Toggle full session menu" })

if is_file_exists("/usr/bin/rog-control-center") then
    hl.bind("XF86Launch3", hl.dsp.exec_cmd("$HOME/.config/hypr/custom/scripts/toggle-rog"), { description = "Armoury Crate - Toggle ROG Control Center" })
end
