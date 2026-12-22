-- Starts DarkShadow Shell's own Hyprland config inside the Frost session.
local config = os.getenv("HOME") .. "/.config/hypr/"
local file = io.open(config .. "hyprland.lua")
if not file then
    -- The shell was removed while this session is still running.
    dofile("/usr/share/frost-desktop/hyprland.lua")
    return
end
file:close()
package.path = config .. "?.lua;" .. package.path
dofile(config .. "hyprland.lua")
if os.getenv("FROST_SOFTWARE") == "1" then
    hl.config({
        animations = { enabled = false },
        decoration = { shadow = { enabled = false }, blur = { enabled = false } },
        cursor = { no_hardware_cursors = 1 },
    })
end
hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/bin/frost-shell")
end)
