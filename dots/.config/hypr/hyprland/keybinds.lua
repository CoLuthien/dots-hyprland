-- Translated from keybinds.conf. User's mainMod is ALT (not upstream's SUPER).
-- Lines ending with `# [hidden]` in the .conf are preserved as Lua comments where relevant.
-- Many upstream binds were intentionally commented out by the user; those are kept as `--` comments.

require("hyprland.lib")
require("hyprland.variables")
if is_file_exists(HOME .. "/.config/hypr/custom/variables.lua") then
    require("custom.variables")
end

local qsConfig = "ii"
local qsScripts = "$HOME/.config/quickshell/" .. qsConfig .. "/scripts"
local hyprScripts = "$HOME/.config/hypr/hyprland/scripts"
local qsIpcCall = "qs -c " .. qsConfig .. " ipc call"
local qsIsAlive = qsIpcCall .. " TEST_ALIVE"

--##! Shell
-- These absolutely need to be on top, or they won't work consistently
-- bindid = ALT, Super_L, Toggle search, global, quickshell:searchToggleRelease -- Toggle search
-- bindid = ALT, Super_R, Toggle search, global, quickshell:searchToggleRelease -- [hidden] Toggle search
hl.bind("ALT + Super_L",
    hl.dsp.exec_cmd(qsIsAlive .. " || pkill fuzzel || fuzzel"),
    { description = "Launcher (fallback)" })
hl.bind("ALT + Super_R",
    hl.dsp.exec_cmd(qsIsAlive .. " || pkill fuzzel || fuzzel"))
-- binditn = ALT, catchall, global, quickshell:searchToggleReleaseInterrupt -- [hidden]
hl.bind("CTRL + ALT_L", hl.dsp.global("quickshell:searchToggleReleaseInterrupt"))
hl.bind("CTRL + ALT_R", hl.dsp.global("quickshell:searchToggleReleaseInterrupt"))
hl.bind("ALT + mouse:272", hl.dsp.global("quickshell:searchToggleReleaseInterrupt"))
hl.bind("ALT + mouse:273", hl.dsp.global("quickshell:searchToggleReleaseInterrupt"))
hl.bind("ALT + mouse:274", hl.dsp.global("quickshell:searchToggleReleaseInterrupt"))
hl.bind("ALT + mouse:275", hl.dsp.global("quickshell:searchToggleReleaseInterrupt"))
hl.bind("ALT + mouse:276", hl.dsp.global("quickshell:searchToggleReleaseInterrupt"))
hl.bind("ALT + mouse:277", hl.dsp.global("quickshell:searchToggleReleaseInterrupt"))
hl.bind("ALT + mouse_up", hl.dsp.global("quickshell:searchToggleReleaseInterrupt"))
hl.bind("ALT + mouse_down", hl.dsp.global("quickshell:searchToggleReleaseInterrupt"))

-- bindit = ,ALT_L, global, quickshell:workspaceNumber -- [hidden]
-- bindit = ,ALT_R, global, quickshell:workspaceNumber -- [hidden]
-- hl.bind("ALT + Tab", hl.dsp.global("quickshell:overviewWorkspacesToggle"), { description = "Toggle overview" })
-- hl.bind("ALT + V", hl.dsp.global("quickshell:overviewClipboardToggle"), { description = "Clipboard history >> clipboard" })
hl.bind("ALT + V", hl.dsp.exec_cmd("qs -c ii ipc call clipboardWidget toggle"),
    { description = "Clipboard widget" })

hl.bind("ALT + Period", hl.dsp.global("quickshell:overviewEmojiToggle"),
    { description = "Emoji >> clipboard" })

hl.bind("ALT + SHIFT + A", hl.dsp.global("quickshell:sidebarLeftToggle"),
    { description = "Toggle left sidebar" })
hl.bind("ALT + SHIFT + Semicolon", hl.dsp.global("quickshell:sidebarRightToggle"),
    { description = "Toggle right sidebar" })

-- hl.bind("ALT + B", hl.dsp.global("quickshell:sidebarLeftToggle")) -- [hidden]
-- hl.bind("ALT + O", hl.dsp.global("quickshell:sidebarLeftToggle")) -- [hidden]
-- hl.bind("ALT + N", hl.dsp.global("quickshell:sidebarRightToggle"), { description = "Toggle right sidebar" })

hl.bind("ALT + Slash", hl.dsp.global("quickshell:cheatsheetToggle"),
    { description = "Toggle cheatsheet" })
hl.bind("ALT + K", hl.dsp.global("quickshell:oskToggle"),
    { description = "Toggle on-screen keyboard" })
hl.bind("ALT + M", hl.dsp.global("quickshell:mediaControlsToggle"),
    { description = "Toggle media controls" })
hl.bind("ALT + G", hl.dsp.global("quickshell:overlayToggle"),
    { description = "Toggle overlay" })
-- hl.bind("ALT + J", hl.dsp.global("quickshell:barToggle"), { description = "Toggle bar" })
hl.bind("CTRL + ALT + Delete",
    hl.dsp.exec_cmd(qsIsAlive .. " || pkill wlogout || wlogout -p layer-shell"),
    { description = "Session menu (fallback)" })
hl.bind("SHIFT + ALT + ALT + Slash",
    hl.dsp.exec_cmd("qs -p ~/.config/quickshell/" .. qsConfig .. "/welcome.qml"),
    { description = "Launch welcome app" })

hl.bind("XF86MonBrightnessUp",
    hl.dsp.exec_cmd(qsIpcCall .. " brightness increment || brightnessctl s 5%+"),
    { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",
    hl.dsp.exec_cmd(qsIpcCall .. " brightness decrement || brightnessctl s 5%-"),
    { locked = true, repeating = true })
hl.bind("XF86AudioRaiseVolume",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+ -l 1.5"),
    { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"),
    { locked = true, repeating = true })

hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SINK@ toggle"), { locked = true })
hl.bind("ALT + SHIFT + M", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SINK@ toggle"),
    { locked = true, description = "Toggle mute" })
hl.bind("ALT + XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SOURCE@ toggle"),
    { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SOURCE@ toggle"),
    { locked = true })
hl.bind("ALT + ALT + M", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SOURCE@ toggle"),
    { locked = true, description = "Toggle mic" })

hl.bind("CTRL + ALT + T",
    hl.dsp.exec_cmd(qsIsAlive .. " || ~/.config/quickshell/" .. qsConfig .. "/scripts/colors/switchwall.sh"),
    { description = "Change wallpaper (fallback)" })
hl.bind("ALT + SHIFT + R",
    hl.dsp.exec_cmd("killall -w ags agsv1 gjs ydotool qs quickshell 2>/dev/null; qs -c " .. qsConfig .. " &"),
    { description = "Restart widgets" })

-- hl.bind("ALT + SHIFT + W", hl.dsp.exec_cmd("~/.config/hypr/hyprland/scripts/toggle_layout.sh"),
--     { description = "Toggle layout (hy3 <-> dwindle)" })
-- hl.bind("ALT + SHIFT + W", hl.dsp.global("quickshell:panelFamilyCycle"),
--     { description = "Cycle panel family" })

--##! Utilities
-- Screenshot, Record, OCR, Color picker, Clipboard history
-- hl.bind("ALT + V", hl.dsp.exec_cmd(
--     qsIsAlive .. " || pkill fuzzel || cliphist list | fuzzel --match-mode fzf --dmenu | cliphist decode | wl-copy"),
--     { description = "Clipboard history >> clipboard (fallback)" })
hl.bind("ALT + Period",
    hl.dsp.exec_cmd(qsIsAlive .. " || pkill fuzzel || " .. hyprScripts .. "/fuzzel-emoji.sh copy"),
    { description = "Emoji >> clipboard (fallback)" })
hl.bind("ALT + S", hl.dsp.global("quickshell:regionScreenshot"),
    { description = "Screen snip" })
-- hl.bind("ALT + SHIFT + S",
--     hl.dsp.exec_cmd(qsIsAlive .. " || pidof slurp || hyprshot --freeze --clipboard-only --mode region --silent"),
--     { description = "Screen snip (fallback)" })
-- hl.bind("ALT + SHIFT + A", hl.dsp.global("quickshell:regionSearch"),
--     { description = "Google Lens" })
-- hl.bind("ALT + SHIFT + A",
--     hl.dsp.exec_cmd(qsIsAlive .. " || pidof slurp || " .. hyprScripts .. "/snip_to_search.sh"),
--     { description = "Google Lens (fallback)" })

-- OCR
hl.bind("ALT + SHIFT + O", hl.dsp.global("quickshell:regionOcr"),
    { description = "Character recognition >> clipboard" })
hl.bind("ALT + SHIFT + X", hl.dsp.exec_cmd(
    qsIsAlive ..
    " || pidof slurp || grim -g \"$(slurp $SLURP_ARGS)\" \"/tmp/ocr_image.png\" && tesseract \"/tmp/ocr_image.png\" stdout -l $(tesseract --list-langs | awk 'NR>1{print $1}' | tr '\\\\n' '+' | sed 's/\\\\+$/\\\\n/') | wl-copy && rm \"/tmp/ocr_image.png\""
))
hl.bind("ALT + SHIFT + T", hl.dsp.exec_cmd(
    qsIsAlive ..
    " || pidof slurp || grim -g \"$(slurp $SLURP_ARGS)\" \"/tmp/ocr_image.png\" && tesseract \"/tmp/ocr_image.png\" stdout -l $(tesseract --list-langs | awk 'NR>1{print $1}' | tr '\\\\n' '+' | sed 's/\\\\+$/\\\\n/') | wl-copy && rm \"/tmp/ocr_image.png\""
))

-- Color picker
hl.bind("ALT + SHIFT + C", hl.dsp.exec_cmd("hyprpicker -a"),
    { description = "Pick color (Hex) >> clipboard" })
-- Fullscreen screenshot
hl.bind("Print", hl.dsp.exec_cmd("grim - | wl-copy"),
    { locked = true, description = "Screenshot >> clipboard" })
hl.bind("CTRL + Print",
    hl.dsp.exec_cmd(
        "mkdir -p $(xdg-user-dir PICTURES)/Screenshots && grim $(xdg-user-dir PICTURES)/Screenshots/Screenshot_\"$(date '+%Y-%m-%d_%H.%M.%S')\".png"
    ),
    { locked = true, non_consuming = true, description = "Screenshot >> clipboard & file (file)" })
hl.bind("CTRL + Print", hl.dsp.exec_cmd("grim - | wl-copy"),
    { locked = true, non_consuming = true })
-- Recording stuff (all commented out by user)
-- hl.bind("ALT + SHIFT + R", hl.dsp.global("quickshell:regionRecord"), { description = "Record region (no sound)" })
-- hl.bind("ALT + SHIFT + R", hl.dsp.exec_cmd(qsIsAlive .. " || " .. qsScripts .. "/videos/record.sh"))
-- hl.bind("ALT + ALT + R", hl.dsp.global("quickshell:regionRecord"))
-- hl.bind("ALT + ALT + R", hl.dsp.exec_cmd(qsIsAlive .. " || " .. qsScripts .. "/videos/record.sh"))
-- hl.bind("CTRL + ALT + R", hl.dsp.exec_cmd(qsScripts .. "/videos/record.sh --fullscreen"))
-- hl.bind("ALT + SHIFT + ALT + R", hl.dsp.exec_cmd(qsScripts .. "/videos/record.sh --fullscreen --sound"),
--     { description = "Record screen (with sound)" })
-- AI
-- hl.bind("ALT + SHIFT + ALT + mouse:273", hl.dsp.exec_cmd(hyprScripts .. "/ai/primary-buffer-query.sh"),
--     { description = "AI summary for selected text" })

--#!
--##! Window
-- Focusing
hl.bind("ALT + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Move" })
hl.bind("ALT + mouse:274", hl.dsp.window.drag(), { mouse = true })
hl.bind("ALT + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize" })
--/# bind = ALT, ←/↑/→/↓,, -- Focus in direction
-- hl.bind("ALT + BracketLeft", hl.dsp.focus({ direction = "l" })) -- [hidden]
-- hl.bind("ALT + BracketRight", hl.dsp.focus({ direction = "r" })) -- [hidden]
--/# bind = ALT+SHIFT, ←/↑/→/↓,, -- Move in direction
hl.bind("ALT + F4", hl.dsp.window.close(), { description = "Close (Windows)" })
hl.bind("ALT + Q", hl.dsp.window.close(), { description = "Close" })
-- hl.bind("ALT + SHIFT + ALT + Q", hl.dsp.exec_cmd("hyprctl kill"), { description = "Forcefully zap a window" })

-- Window split ratio
--/# binde = ALT, ;/',, -- Adjust split ratio
hl.bind("ALT + Semicolon", hl.dsp.layout("splitratio -0.1"), { repeating = true })
hl.bind("ALT + Apostrophe", hl.dsp.layout("splitratio +0.1"), { repeating = true })
-- hl.bind("ALT + ALT + F", hl.dsp.window.fullscreen_state({ internal = 0, client = 3, action = "toggle" }),
--     { description = "Fullscreen spoof" })
hl.bind("ALT + P", hl.dsp.window.pin(), { description = "Pin" })

--/# bind = ALT+ALT, Hash,, -- Send to workspace # (1, 2, 3,...)

--# #/# bind = ALT+SHIFT, Scroll ↑/↓,, -- Send to workspace left/right
hl.bind("ALT + ALT + mouse_down", hl.dsp.window.move({ workspace = "-1" }))
hl.bind("ALT + ALT + mouse_up", hl.dsp.window.move({ workspace = "+1" }))

-- hl.bind("ALT + ALT + S",
--     hl.dsp.window.move({ workspace = "special:special", follow = false }), { description = "Send to scratchpad" })

-- hl.bind("CTRL + ALT + S", hl.dsp.workspace.toggle_special("special")) -- [hidden]

--##! Workspace

--/# bind = CTRL+ALT, ←/→,, -- Focus left/right
hl.bind("CTRL + ALT + Right", hl.dsp.focus({ workspace = "r+1" }))
hl.bind("CTRL + ALT + Left", hl.dsp.focus({ workspace = "r-1" }))
--/# bind = CTRL+ALT+ALT, ←/→,, -- [hidden] Focus busy left/right
hl.bind("CTRL + ALT + ALT + Right", hl.dsp.focus({ workspace = "m+1" }))
hl.bind("CTRL + ALT + ALT + Left", hl.dsp.focus({ workspace = "m-1" }))
--/# bind = ALT, Page_↑/↓,, -- Focus left/right
hl.bind("ALT + Page_Down", hl.dsp.focus({ workspace = "+1" }))
hl.bind("ALT + Page_Up", hl.dsp.focus({ workspace = "-1" }))
hl.bind("CTRL + ALT + Page_Down", hl.dsp.focus({ workspace = "r+1" }))
hl.bind("CTRL + ALT + Page_Up", hl.dsp.focus({ workspace = "r-1" }))
--/# bind = ALT, Scroll ↑/↓,, -- Focus left/right
hl.bind("ALT + mouse_up", hl.dsp.focus({ workspace = "+1" }))
hl.bind("ALT + mouse_down", hl.dsp.focus({ workspace = "-1" }))
hl.bind("CTRL + ALT + mouse_up", hl.dsp.focus({ workspace = "r+1" }))
hl.bind("CTRL + ALT + mouse_down", hl.dsp.focus({ workspace = "r-1" }))
-- Special (commented out by user)
-- hl.bind("ALT + S", hl.dsp.workspace.toggle_special("special"), { description = "Toggle scratchpad" })
-- hl.bind("ALT + mouse:275", hl.dsp.workspace.toggle_special("special"))
-- hl.bind("CTRL + ALT + BracketLeft", hl.dsp.focus({ workspace = "-1" }))
-- hl.bind("CTRL + ALT + BracketRight", hl.dsp.focus({ workspace = "+1" }))
-- hl.bind("CTRL + ALT + Up", hl.dsp.focus({ workspace = "r-5" }))
-- hl.bind("CTRL + ALT + Down", hl.dsp.focus({ workspace = "r+5" }))

--##! Virtual machines
-- (User commented out the VM submap toggle binds in keybinds.conf)
-- hl.bind("ALT + ALT + F1", ...)

--#!
-- Testing
hl.bind("ALT + ALT + F11",
    hl.dsp.exec_cmd(
        "bash -c 'RANDOM_IMAGE=$(find ~/Pictures -type f | grep -v -i \"nipple\" | grep -v -i \"pussy\" | shuf -n 1); ACTION=$(notify-send \"Test notification with body image\" \"This notification should contain your user account <b>image</b> and <a href=\\\"https://discord.com/app\\\">Discord</a> <b>icon</b>. Oh and here is a random image in your Pictures folder: <img src=\\\"$RANDOM_IMAGE\\\" alt=\\\"Testing image\\\"/>\" -a \"Hyprland keybind\" -p -h \"string:image-path:/var/lib/AccountsService/icons/$USER\" -t 6000 -i \"discord\" -A \"openImage=Profile image\" -A \"action2=Open the random image\" -A \"action3=Useless button\"); [[ $ACTION == *openImage ]] && xdg-open \"/var/lib/AccountsService/icons/$USER\"; [[ $ACTION == *action2 ]] && xdg-open \"$RANDOM_IMAGE\"'"
    )
)
hl.bind("ALT + ALT + F12",
    hl.dsp.exec_cmd(
        "bash -c 'RANDOM_IMAGE=$(find ~/Pictures -type f | grep -v -i \"nipple\" | grep -v -i \"pussy\" | shuf -n 1); ACTION=$(notify-send \"Test notification\" \"This notification should contain a random image in your <b>Pictures</b> folder and <a href=\\\"https://discord.com/app\\\">Discord</a> <b>icon</b>.\\n<i>Flick right to dismiss!</i>\" -a \"Discord (fake)\" -p -h \"string:image-path:$RANDOM_IMAGE\" -t 6000 -i \"discord\" -A \"openImage=Profile image\" -A \"action2=Useless button\"); [[ $ACTION == *openImage ]] && xdg-open \"/var/lib/AccountsService/icons/$USER\"'"
    )
)
hl.bind("ALT + ALT + Equal",
    hl.dsp.exec_cmd("notify-send \"Urgent notification\" \"Ah hell no\" -u critical -a 'Hyprland keybind'"))

--##! Session
hl.bind("CTRL + ALT + L", hl.dsp.exec_cmd("loginctl lock-session"),
    { description = "Lock" })
hl.bind("CTRL + ALT + H", hl.dsp.exec_cmd("systemctl suspend || loginctl suspend"),
    { locked = true, description = "Suspend system" })
-- hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("systemctl suspend || loginctl suspend"), { locked = true }) -- [hidden] Suspend when laptop lid closed
-- hl.bind("CTRL + SHIFT + ALT + ALT + Delete", hl.dsp.exec_cmd("systemctl poweroff || loginctl poweroff"),
--     { description = "Shutdown" }) -- [hidden] Power off

--##! Screen
-- Zoom
local function zoomfunction(value)
    local zoomvalue = hl.get_config("cursor:zoom_factor")
    if (zoomvalue + value) > 3.0 then
        hl.config({ cursor = { zoom_factor = 3.0 } })
    elseif (zoomvalue + value) < 1.0 then
        hl.config({ cursor = { zoom_factor = 1.0 } })
    else
        hl.config({ cursor = { zoom_factor = zoomvalue + value } })
    end
end
hl.bind("ALT + Minus", hl.dsp.exec_cmd(qsIpcCall .. " zoom zoomOut"),
    { repeating = true, description = "Zoom out" })
hl.bind("ALT + Equal", hl.dsp.exec_cmd(qsIpcCall .. " zoom zoomIn"),
    { repeating = true, description = "Zoom in" })
hl.bind("ALT + Minus",
    hl.dsp.exec_cmd(qsIsAlive .. " || ~/.config/hypr/hyprland/scripts/zoom.sh decrease 0.1"),
    { repeating = true })
hl.bind("ALT + Equal",
    hl.dsp.exec_cmd(qsIsAlive .. " || ~/.config/hypr/hyprland/scripts/zoom.sh increase 0.1"),
    { repeating = true })
-- Zoom with keypad
hl.bind("ALT + code:82", hl.dsp.exec_cmd(qsIpcCall .. " zoom zoomOut"), { repeating = true })
hl.bind("ALT + code:86", hl.dsp.exec_cmd(qsIpcCall .. " zoom zoomIn"), { repeating = true })
hl.bind("ALT + code:82",
    hl.dsp.exec_cmd(qsIsAlive .. " || ~/.config/hypr/hyprland/scripts/zoom.sh decrease 0.1"),
    { repeating = true })
hl.bind("ALT + code:86",
    hl.dsp.exec_cmd(qsIsAlive .. " || ~/.config/hypr/hyprland/scripts/zoom.sh increase 0.1"),
    { repeating = true })

--##! Media
hl.bind("ALT + SHIFT + N",
    hl.dsp.exec_cmd(
        "playerctl next || playerctl position `bc <<< \"100 * $(playerctl metadata mpris:length) / 1000000 / 100\"`"),
    { locked = true, description = "Next track" })
-- hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next || playerctl position `bc <<< \"100 * $(playerctl metadata mpris:length) / 1000000 / 100\"`"), { locked = true })
-- hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
-- hl.bind("ALT + SHIFT + ALT + mouse:275", hl.dsp.exec_cmd("playerctl previous"))
-- hl.bind("ALT + SHIFT + ALT + mouse:276", hl.dsp.exec_cmd("playerctl next || playerctl position `bc <<< \"100 * $(playerctl metadata mpris:length) / 1000000 / 100\"`"))
-- hl.bind("ALT + SHIFT + B", hl.dsp.exec_cmd("playerctl previous"), { locked = true, description = "Previous track" })
-- hl.bind("ALT + SHIFT + P", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Play/pause media" })
-- hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
-- hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })

--##! Apps
hl.bind("ALT + Return", hl.dsp.exec_cmd("${TERMINAL}"))
-- hl.bind("ALT + T", hl.dsp.exec_cmd("~/.config/hypr/hyprland/scripts/launch_first_available.sh \"${TERMINAL}\" \"alacritty\" \"wezterm\" \"konsole\" \"kgx\" \"uxterm\" \"xterm\"")) -- [hidden] (terminal) (alt)
-- hl.bind("CTRL + ALT + T", hl.dsp.exec_cmd("~/.config/hypr/hyprland/scripts/launch_first_available.sh \"${TERMINAL}\" \"alacritty\" \"wezterm\" \"konsole\" \"kgx\" \"uxterm\" \"xterm\"")) -- [hidden] (terminal) (for Ubuntu people)
hl.bind("ALT + N",
    hl.dsp.exec_cmd(
        "~/.config/hypr/hyprland/scripts/launch_first_available.sh \"dolphin\" \"nautilus\" \"nemo\" \"thunar\" \"${TERMINAL}\" \"alacritty zsh -c yazi\""),
    { description = "File manager" })
-- hl.bind("ALT + W", hl.dsp.exec_cmd("~/.config/hypr/hyprland/scripts/launch_first_available.sh \"google-chrome-stable\" \"zen-browser\" \"firefox\" \"brave\" \"chromium\" \"microsoft-edge-stable\" \"opera\" \"librewolf\""), { description = "Browser" })
-- hl.bind("ALT + C", hl.dsp.exec_cmd("..."), { description = "Code editor" })
hl.bind("CTRL + ALT + SHIFT + ALT + W",
    hl.dsp.exec_cmd(
        "~/.config/hypr/hyprland/scripts/launch_first_available.sh \"wps\" \"onlyoffice-desktopeditors\" \"libreoffice\""),
    { description = "Office software" })
-- hl.bind("ALT + X", hl.dsp.exec_cmd("~/.config/hypr/hyprland/scripts/launch_first_available.sh \"kate\" \"gnome-text-editor\" \"emacs\" \"neovim\""), { description = "Text editor" })
hl.bind("CTRL + ALT + V",
    hl.dsp.exec_cmd("~/.config/hypr/hyprland/scripts/launch_first_available.sh \"pavucontrol-qt\" \"pavucontrol\""),
    { description = "Volume mixer" })
hl.bind("ALT + I",
    hl.dsp.exec_cmd(
        "XDG_CURRENT_DESKTOP=gnome ~/.config/hypr/hyprland/scripts/launch_first_available.sh \"qs -p ~/.config/quickshell/" ..
        qsConfig ..
        "/settings.qml\" \"systemsettings\" \"gnome-control-center\" \"better-control\""),
    { description = "Settings app" })
hl.bind("CTRL + SHIFT + Escape",
    hl.dsp.exec_cmd(
        "~/.config/hypr/hyprland/scripts/launch_first_available.sh \"gnome-system-monitor\" \"plasma-systemmonitor --page-name Processes\" \"command -v btop && alacritty zsh -c btop\""),
    { description = "Task manager" })

-- Cursed stuff
-- Make window not amogus large
hl.bind("CTRL + ALT + Backslash", hl.dsp.window.resize({ x = 640, y = 480, "exact" }))
