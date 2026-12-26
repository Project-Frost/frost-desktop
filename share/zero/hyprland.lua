-- Frost Zero. Your own settings go in ~/.config/frost-zero/hyprland.lua, which is read last.
local home = (os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config") .. "/frost-zero"
local software = os.getenv("FROST_SOFTWARE") == "1"
local ok, look = pcall(dofile, home .. "/current/look.lua")
if not ok or type(look) ~= "table" then
    look = { bg = "070b16", accent = "6ea8ff", accent2 = "a78bff", muted = "52617f", gaps = true, scale = "auto", layout = "us" }
end
local d = hl.dsp

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = tonumber(look.scale) or "auto" })
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.config({
    general = {
        layout = "dwindle",
        gaps_in = look.gaps and 5 or 0, gaps_out = look.gaps and 10 or 0,
        border_size = 2,
        resize_on_border = true,
        col = {
            active_border = { colors = { "rgb(" .. look.accent .. ")", "rgb(" .. look.accent2 .. ")" }, angle = 45 },
            inactive_border = "rgba(" .. look.muted .. "66)",
        },
    },
    dwindle = { preserve_split = true, force_split = 2 },
    decoration = {
        rounding = look.round and 10 or 0,
        shadow = { enabled = not software, range = 6, render_power = 3, color = 0x66000000 },
        blur = { enabled = not software, size = 6, passes = 3, vibrancy = 0.15 },
    },
    animations = { enabled = not software },
    input = {
        kb_layout = look.layout,
        kb_options = look.layout:find(",") and "grp:alt_shift_toggle" or "",
        follow_mouse = 1,
        repeat_rate = 40, repeat_delay = 300,
        touchpad = { natural_scroll = true, tap_to_click = true, disable_while_typing = true },
    },
    cursor = { no_hardware_cursors = software and 1 or 2 },
    misc = {
        disable_hyprland_logo = true, disable_splash_rendering = true, focus_on_activate = true,
        background_color = "rgb(" .. look.bg .. ")",
    },
    ecosystem = { no_update_news = true, no_donation_nag = true },
})

hl.curve("out", { type = "bezier", points = {{0.23, 1}, {0.32, 1}} })
hl.curve("quick", { type = "bezier", points = {{0.15, 0}, {0.1, 1}} })
for _, spec in ipairs({
    {"windows", 3.6, "out"}, {"windowsIn", 3.2, "out", "popin 88%"}, {"windowsOut", 1.4, "quick", "popin 90%"},
    {"border", 4.5, "out"}, {"fade", 2.2, "quick"}, {"layers", 2.4, "out", "fade"},
    {"workspaces", 2.6, "out", "slidefade 12%"}, {"specialWorkspace", 2.8, "out", "slidevert"},
}) do
    hl.animation({ leaf = spec[1], speed = spec[2], enabled = true, bezier = spec[3], style = spec[4] })
end

-- kitty would open maximized over the others after it was maximized in another desktop.
hl.window_rule({ name = "zero-tiled", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({ name = "zero-float", match = { class = "^(frost-calc|org.pulseaudio.pavucontrol|xdg-desktop-portal.*)$" }, float = true, center = true })
hl.window_rule({ name = "zero-game", match = { class = "^frost-game$" }, fullscreen = true })
if not software then
    hl.layer_rule({ name = "zero-glass", match = { namespace = "^frost-zero-(bar|menu|toast|osd)$" }, blur = true, ignore_alpha = 0.2 })
end

-- ---- keys. Super + K lists them, with these descriptions.
local function run(keys, text, command, more)
    local options = more or {}
    options.description = text
    hl.bind(keys, d.exec_cmd(command), options)
end
local function shell(keys, text, name) hl.bind(keys, d.global("frost-zero:" .. name), { description = text }) end
local function key(keys, text, action, more)
    local options = more or {}
    options.description = text
    hl.bind(keys, action, options)
end

-- The standard keys of Hyprland.
run("SUPER + Q", "Terminal", "kitty")
key("SUPER + C", "Close the window", d.window.close())
shell("SUPER + M", "Log out", "logout")
run("SUPER + E", "Files", "xdg-open \"$HOME\"")
key("SUPER + V", "Float the window or tile it again", d.window.float({ action = "toggle" }))
shell("SUPER + R", "Apps", "apps")
key("SUPER + P", "Keep the window's own size", d.window.pseudo())
key("SUPER + J", "Split the other way", d.layout("togglesplit"))
key("SUPER + S", "Show the hidden workspace", d.workspace.toggle_special("magic"))
key("SUPER + SHIFT + S", "Move the window to the hidden workspace", d.window.move({ workspace = "special:magic" }))
key("SUPER + mouse:272", "Move the window", d.window.drag(), { mouse = true })
key("SUPER + mouse:273", "Resize the window", d.window.resize(), { mouse = true })
key("SUPER + mouse_down", "Next workspace", d.focus({ workspace = "e+1" }))
key("SUPER + mouse_up", "Previous workspace", d.focus({ workspace = "e-1" }))
for _, side in ipairs({"left", "right", "up", "down"}) do
    key("SUPER + " .. side, "Focus the window " .. (side == "up" and "above" or side == "down" and "below" or "on the " .. side), d.focus({ direction = side }))
end
for n = 1, 10 do
    local number = tostring(n % 10)
    key("SUPER + " .. number, "Workspace " .. n, d.focus({ workspace = n }))
    key("SUPER + SHIFT + " .. number, "Move the window to workspace " .. n, d.window.move({ workspace = n }))
end

-- Frost's own.
shell("SUPER + Space", "Apps", "apps")
shell("SUPER + ALT + Space", "Frost menu", "main")
shell("SUPER + K", "All keys", "keys")
shell("SUPER + Escape", "Lock, log out, shut down", "system")
shell("SUPER + T", "Choose a theme", "theme")
run("SUPER + SHIFT + T", "Next theme", "frost-zero theme next")
shell("SUPER + W", "Choose a background", "background")
run("SUPER + SHIFT + W", "Next background", "frost-zero background next")
shell("SUPER + SHIFT + V", "Clipboard history", "clipboard")
shell("SUPER + period", "Emoji", "emoji")
shell("SUPER + Tab", "Open windows", "windows")
shell("SUPER + I", "Settings", "setup")
shell("SUPER + O", "Switches", "toggle")
shell("SUPER + X", "Screenshots and recording", "capture")
shell("SUPER + D", "Do not disturb", "quiet")
shell("SUPER + comma", "Dismiss the notifications", "dismiss")
run("SUPER + Return", "Terminal", "kitty")
run("SUPER + B", "Web browser", "frost-zero open https://duckduckgo.com")
run("SUPER + N", "Notes", "frost-app notes")
run("SUPER + G", "Game Mode", "frost-game")
run("SUPER + SHIFT + A", "Frost Store", "frost-store")
run("SUPER + L", "Lock the screen", "frost-zero lock")
key("SUPER + F", "Full screen", d.window.fullscreen({ action = "toggle", mode = "fullscreen" }))
key("SUPER + SHIFT + F", "Maximize", d.window.fullscreen({ action = "toggle", mode = "maximized" }))
key("ALT + Tab", "Next window", d.window.cycle_next())
key("ALT + F4", "Close the window", d.window.close())
for _, side in ipairs({"left", "right", "up", "down"}) do
    key("SUPER + SHIFT + " .. side, "Move the window " .. side, d.window.move({ direction = side }))
    local x = side == "left" and -60 or side == "right" and 60 or 0
    local y = side == "up" and -60 or side == "down" and 60 or 0
    key("SUPER + CTRL + " .. side, "Resize the window " .. side, d.window.resize({ x = x, y = y, relative = true }), { repeating = true })
end
run("SUPER + SHIFT + Space", "Show or hide the bar", "frost-zero toggle bar")
run("SUPER + BackSpace", "Gaps between windows", "frost-zero toggle gaps")
run("SUPER + SHIFT + BackSpace", "Round corners", "frost-zero toggle round")
run("SUPER + SHIFT + N", "Night light", "frost-zero toggle night")
run("Print", "Screenshot of an area", "frost-zero shot region")
run("SHIFT + Print", "Screenshot of the screen", "frost-zero shot screen")
run("CTRL + Print", "Screenshot of the window", "frost-zero shot window")
run("SUPER + SHIFT + R", "Start or stop a recording", "frost-zero record")
run("ALT + Print", "Start or stop a recording", "frost-zero record")
run("SUPER + Print", "Pick a colour", "frost-zero pick")
run("CTRL + ALT + T", "Terminal", "kitty")
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

for name, spec in pairs({
    XF86AudioRaiseVolume = {"Louder", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"},
    XF86AudioLowerVolume = {"Quieter", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"},
    XF86AudioMute = {"Mute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"},
    XF86AudioMicMute = {"Mute the microphone", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"},
    XF86MonBrightnessUp = {"Brighter", "brightnessctl -e4 -n2 set 5%+"},
    XF86MonBrightnessDown = {"Darker", "brightnessctl -e4 -n2 set 5%-"},
    XF86AudioPlay = {"Play or pause", "playerctl play-pause"}, XF86AudioPause = {"Play or pause", "playerctl play-pause"},
    XF86AudioNext = {"Next song", "playerctl next"}, XF86AudioPrev = {"Previous song", "playerctl previous"},
}) do
    run(name, spec[1], spec[2], { repeating = name:find("Volume") ~= nil or name:find("Bright") ~= nil, locked = true })
end

hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/bin/frost-zero-session --shell")
end)

local own = io.open(home .. "/hyprland.lua")
if own then
    own:close()
    dofile(home .. "/hyprland.lua")
end
