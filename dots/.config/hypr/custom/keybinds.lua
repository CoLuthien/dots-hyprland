-- hy3 plugin dispatchers are exposed under hl.plugin.hy3 (see https://github.com/outfoxxed/hy3)
-- factories return dispatcher functions: hy3.move_focus, hy3.move_window, hy3.change_group, hy3.toggle_focus_layer.

local hy3 = hl.plugin and hl.plugin.hy3 or nil
local function hy3bind(keys, factory, ...)
    -- Defensive: if hy3 isn't loaded yet at config-eval time, skip silently rather than crash.
    if hy3 and factory then
        hl.bind(keys, factory(...))
    end
end

--##! User
hl.bind("CTRL+SUPER+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/illogical-impulse/config.json"),
    { description = "Edit shell config" })
hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"),
    { description = "Edit user keybinds" })

hl.bind("ALT + D", hl.dsp.global("quickshell:appLauncherToggle"),
    { release = true, description = "Toggle app launcher" })

hl.bind("ALT + SHIFT + E", hl.dsp.global("quickshell:sessionToggle"),
    { description = "Toggle session menu" })

hl.bind("ALT + SHIFT + Return", hl.dsp.global("quickshell:dropdownTerminalToggle"),
    { description = "Toggle dropdown terminal" })

-- ##! Window (from custom/window-rules.conf)
-- Positioning mode
hl.bind("ALT + SHIFT + Space", hl.dsp.window.float({ action = "toggle" }),
    { description = "Float/Tile" })
if hy3 then
    hl.bind("ALT + Space", hy3.toggle_focus_layer(), { description = "Toggle focus layer (floating <-> tiled)" })
end
hl.bind("ALT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }),
    { description = "Maximize" })

-- hy3 focus movement (hjkl with warp)
if hy3 then
    hl.bind("ALT + H", hy3.move_focus("l", { warp = true }), { description = "Focus left" })
    hl.bind("ALT + L", hy3.move_focus("r", { warp = true }), { description = "Focus right" })
    hl.bind("ALT + K", hy3.move_focus("u", { warp = true }), { description = "Focus up" })
    hl.bind("ALT + J", hy3.move_focus("d", { warp = true }), { description = "Focus down" })

    hl.bind("ALT + Left",  hy3.move_focus("l"))
    hl.bind("ALT + Right", hy3.move_focus("r"))
    hl.bind("ALT + Up",    hy3.move_focus("u"))
    hl.bind("ALT + Down",  hy3.move_focus("d"))

    -- hy3 window movement
    hl.bind("ALT + SHIFT + Left",  hy3.move_window("l"))
    hl.bind("ALT + SHIFT + Right", hy3.move_window("r"))
    hl.bind("ALT + SHIFT + Up",    hy3.move_window("u"))
    hl.bind("ALT + SHIFT + Down",  hy3.move_window("d"))

    hl.bind("ALT + SHIFT + H", hy3.move_window("l"))
    hl.bind("ALT + SHIFT + L", hy3.move_window("r"))
    hl.bind("ALT + SHIFT + K", hy3.move_window("u"))
    hl.bind("ALT + SHIFT + J", hy3.move_window("d"))

    -- hy3 group reshape
    hl.bind("ALT + E", hy3.change_group("opposite"), { description = "Change group: opposite" })
    hl.bind("ALT + W", hy3.change_group("toggletab"), { description = "Change group: toggle tab" })
end

-- Workspace actions (script-based, per-number bindings)
local workspaceScript = "~/.config/hypr/hyprland/scripts/workspace_action.sh"

-- ALT+SHIFT + number-row: movetoworkspacesilent N
local numberRowCodes = { 10, 11, 12, 13, 14, 15, 16, 17, 18, 19 }
for i, code in ipairs(numberRowCodes) do
    hl.bind("ALT + SHIFT + code:" .. code,
        hl.dsp.exec_cmd(workspaceScript .. " movetoworkspacesilent " .. i))
end
-- ALT+SHIFT + keypad numbers: movetoworkspacesilent N
local keypadCodes = { 87, 88, 89, 83, 84, 85, 79, 80, 81, 90 }
for i, code in ipairs(keypadCodes) do
    hl.bind("ALT + SHIFT + code:" .. code,
        hl.dsp.exec_cmd(workspaceScript .. " movetoworkspacesilent " .. i))
end

-- Switching: ALT + number-row -> workspace N
for i, code in ipairs(numberRowCodes) do
    hl.bind("ALT + code:" .. code,
        hl.dsp.exec_cmd(workspaceScript .. " workspace " .. i))
end
-- Switching: ALT + keypad numbers -> workspace N (originally `bindp` = pressed/repeating)
for i, code in ipairs(keypadCodes) do
    hl.bind("ALT + code:" .. code,
        hl.dsp.exec_cmd(workspaceScript .. " workspace " .. i))
end
