hl.config({
    general = {
        col = {
            active_border   = "rgba(958f8dAA)",
            inactive_border = "rgba(4a4644AA)",
        },
    },
    misc = {
        background_color = "rgba(161311FF)",
    },
    plugin = {
        hyprbars = {
            -- Honestly idk if it works like css, but well, why not
            bar_text_font = "Google Sans Flex Medium, Rubik, Geist, AR One Sans, Reddit Sans, Inter, Roboto, Ubuntu, Noto Sans, sans-serif",
            bar_height = 30,
            bar_padding = 10,
            bar_button_padding = 5,
            bar_precedence_over_border = true,
            bar_part_of_window = true,

            bar_color = "rgba(161311FF)",
            ["col.text"] = "rgba(e9e1deFF)",

            -- example buttons (R -> L)
            -- hyprbars-button = color, size, on-click
            ["hyprbars-button"] = {
                "rgb(e9e1de), 13, 󰖭, hyprctl dispatch killactive",
                "rgb(e9e1de), 13, 󰖯, hyprctl dispatch fullscreen 1",
                "rgb(e9e1de), 13, 󰖰, hyprctl dispatch movetoworkspacesilent special",
            },
        },
    },
})

-- User removed the windowrulev2 bordercolor pinned rule; intentionally not ported.
