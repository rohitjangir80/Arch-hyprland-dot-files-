
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -n -c screentime")
    if is_file_exists("/usr/bin/rog-control-center") then
        hl.exec_cmd("rog-control-center --autostart --background")
    end
end)
