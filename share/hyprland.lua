-- Frost Desktop · user applications stay on the native Hyprland display.
local software = os.getenv("FROST_SOFTWARE") == "1"
local d = hl.dsp
local function run(keys, command)
    hl.bind(keys, d.exec_cmd(command))
end

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.config({
    general = {
        layout = "dwindle",
        gaps_in = 6, gaps_out = 14,
        border_size = 2,
        resize_on_border = true,
        col = {
            active_border = { colors = { "rgb(e4c8ff)", "rgb(ffbd9a)" }, angle = 42 },
            inactive_border = "rgba(d9c9f642)",
        },
    },
    dwindle = { preserve_split = true },
    decoration = {
        rounding = 21,
        rounding_power = 3,
        shadow = { enabled = not software, range = 22, render_power = 3, color = 0x55150d2e },
        blur = { enabled = not software, size = 5, passes = 2, vibrancy = 0.13 },
    },
    animations = { enabled = not software },
    input = {
        follow_mouse = 2,
        touchpad = { natural_scroll = true, tap_to_click = true, disable_while_typing = true },
    },
    cursor = { no_hardware_cursors = software and 1 or 2 },
    misc = {
        disable_hyprland_logo = true, disable_splash_rendering = true,
        background_color = "rgb(271e39)",
    },
    ecosystem = { no_update_news = true, no_donation_nag = true },
})

hl.curve("frost", { type = "bezier", points = {{0.18, 0.88}, {0.28, 1}} })
for _, spec in ipairs({
    {"windows", 3.2}, {"windowsIn", 2.8, "popin 93%"}, {"windowsOut", 1.7, "popin 95%"},
    {"workspaces", 3.3, "slide 18%"}, {"layers", 1.8, "fade"}, {"border", 2.7}, {"fade", 1.9},
}) do
    hl.animation({ leaf = spec[1], speed = spec[2], enabled = true, bezier = "frost", style = spec[3] })
end
hl.window_rule({ name = "frost-no-maximize", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
    name = "frost-utilities", match = { class = "^(frost-calc|frost-notes)$" },
    float = true, center = true,
})
hl.window_rule({
    name = "frost-welcome", match = { title = "^Serpantinum on Frost$" },
    float = true, center = true,
})
hl.window_rule({
    name = "frost-game", match = { class = "^frost-game$" }, fullscreen = true,
})
if not software then
    hl.layer_rule({
        name = "frost-panels", match = { namespace = "^frost-(taskbar|panel|popup)$" },
        blur = true, ignore_alpha = 0.15,
    })
end

run("SUPER + Return", "frost-action terminal")
run("CTRL + ALT + T", "frost-action terminal")
run("SUPER + Space", "frost-action apps")
run("SUPER + A", "frost-action controls")
run("SUPER + Tab", "frost-action overview")
run("SUPER + E", "frost-app files")
run("SUPER + N", "frost-app notes")
run("SUPER + G", "frost-game")
run("SUPER + L", "frost-action lock")
run("Print", "frost-action screenshot")
run("SHIFT + Print", "frost-action region")
run("SUPER + Q", "kitty")
hl.bind("SUPER + C", d.window.close())
run("SUPER + M", "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
run("SUPER + R", "frost-action apps")
hl.bind("SUPER + P", d.window.pseudo())
hl.bind("SUPER + S", d.workspace.toggle_special("magic"))
hl.bind("SUPER + SHIFT + S", d.window.move({ workspace = "special:magic" }))
hl.bind("ALT + F4", d.window.close())
hl.bind("ALT + Tab", d.window.cycle_next())
hl.bind("SUPER + F", d.window.fullscreen({ action = "toggle", mode = "fullscreen" }))
hl.bind("SUPER + V", d.window.float({ action = "toggle" }))
hl.bind("SUPER + J", d.layout("togglesplit"))
hl.bind("SUPER + mouse:272", d.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", d.window.resize(), { mouse = true })
for _, direction in ipairs({"left", "right", "up", "down"}) do
    hl.bind("SUPER + " .. direction, d.focus({ direction = direction }))
    hl.bind("SUPER + SHIFT + " .. direction, d.window.move({ direction = direction }))
end
for n = 1, 10 do
    local key = tostring(n % 10)
    hl.bind("SUPER + " .. key, d.focus({ workspace = n }))
    hl.bind("SUPER + SHIFT + " .. key, d.window.move({ workspace = n }))
end
hl.bind("SUPER + mouse_down", d.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up", d.focus({ workspace = "e-1" }))
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

local hardware = {
    XF86AudioRaiseVolume = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+",
    XF86AudioLowerVolume = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-",
    XF86MonBrightnessUp = "brightnessctl -e4 -n2 set 5%+",
    XF86MonBrightnessDown = "brightnessctl -e4 -n2 set 5%-",
    XF86AudioMute = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle",
    XF86AudioMicMute = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle",
}
for key, command in pairs(hardware) do
    hl.bind(key, d.exec_cmd(command), { repeating = true, locked = true })
end
for key, action in pairs({Play="play-pause", Pause="play-pause", Prev="previous", Next="next"}) do
    hl.bind("XF86Audio" .. key, d.exec_cmd("playerctl " .. action), { locked = true })
end

hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/bin/frost-shell")
end)
