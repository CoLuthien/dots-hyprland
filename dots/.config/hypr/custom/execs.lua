hl.on("hyprland.start", function()
    -- Load enabled hyprpm plugins (hy3, hyprexpo, ...)
    hl.exec_cmd("hyprpm reload -n")

    -- Input method
    hl.exec_cmd("fcitx5")
end)
