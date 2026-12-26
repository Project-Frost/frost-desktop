//@ pragma UseQApplication
//@ pragma IconTheme Adwaita
// Frost Zero: bar, menu, notifications, volume display, background and screensaver.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.Notifications

ShellRoot {
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string config: (Quickshell.env("XDG_CONFIG_HOME") || home + "/.config") + "/frost-zero"
    readonly property string runtime: Quickshell.env("XDG_RUNTIME_DIR") + "/frost-zero"
    readonly property string font: "JetBrains Mono"
    readonly property string glyphs: "Symbols Nerd Font Mono"

    // What frost-zero wrote for the chosen theme.
    property var state: ({})
    property var theme: ({bg: "#070b16", fg: "#d3def2", accent: "#6ea8ff", accent2: "#a78bff", muted: "#52617f", panel: "#0f1628",
                          red: "#ff7a93", green: "#7be0b5", yellow: "#ffd28a", blue: "#6ea8ff", magenta: "#c3a6ff", cyan: "#7fe3f0"})
    readonly property var settings: state.settings || ({gaps: true, bar: true, opacity: true, round: false, night: false, scale: "auto", layout: "us"})
    readonly property int corner: settings.round ? 10 : 0
    property bool quiet: false            // do not disturb
    property bool awake: false            // no screensaver and no lock
    property bool recording: false
    property bool saver: false
    property var reminders: []
    readonly property var screen: {
        const name = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
        return Quickshell.screens.find(s => s.name === name) || Quickshell.screens[0]
    }

    function tint(color, alpha) { const c = Qt.color(color); return Qt.rgba(c.r, c.g, c.b, alpha) }
    function run(command) { Quickshell.execDetached(command) }
    function zero(...words) { run(["frost-zero", ...words]) }
    function terminal(command, title) { run(["kitty", "--class", "frost-terminal", "--title", title || "Terminal", "sh", "-c", command]) }
    function hypr(action) { Hyprland.dispatch(action) }
    function say(title, body) { run(["notify-send", "--app-name=Frost Zero", title, body || ""]) }
    function load() { file.reload() }

    FileView {
        id: file
        path: root.config + "/current/state.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try { const data = JSON.parse(text()); root.state = data; root.theme = data.theme } catch (error) { console.warn(error) }
        }
    }

    NotificationServer {
        id: server
        actionsSupported: true; bodySupported: true; imageSupported: true; keepOnReload: false
        onNotification: note => {
            if (root.quiet && note.urgency !== NotificationUrgency.Critical) return
            note.tracked = true
        }
    }
    function dismiss() { for (const note of [...server.trackedNotifications.values]) note.dismiss() }

    // Keys from hyprland.lua.
    component Key: GlobalShortcut { appid: "frost-zero" }
    Key { name: "apps"; onPressed: menu.toggle("apps") }
    Key { name: "main"; onPressed: menu.toggle("main") }
    Key { name: "keys"; onPressed: menu.toggle("keys") }
    Key { name: "system"; onPressed: menu.toggle("system") }
    Key { name: "theme"; onPressed: menu.toggle("theme") }
    Key { name: "background"; onPressed: menu.toggle("background") }
    Key { name: "clipboard"; onPressed: menu.toggle("clipboard") }
    Key { name: "emoji"; onPressed: menu.toggle("emoji") }
    Key { name: "windows"; onPressed: menu.toggle("windows") }
    Key { name: "setup"; onPressed: menu.toggle("setup") }
    Key { name: "toggle"; onPressed: menu.toggle("toggle") }
    Key { name: "capture"; onPressed: menu.toggle("capture") }
    Key { name: "logout"; onPressed: menu.toggle("logout") }
    Key { name: "quiet"; onPressed: { root.quiet = !root.quiet; if (!root.quiet) root.say("Notifications are on") } }
    Key { name: "dismiss"; onPressed: root.dismiss() }
    IpcHandler {
        target: "zero"
        function menu(page: string): void { menu.toggle(page) }
        function reload(): void { root.load() }
        function recording(state: string): void { root.recording = state === "on" }
        function screensaver(): void { root.saver = true }
    }

    // Reminders last until you log out.
    function remind(minutes, text) {
        reminders = [...reminders, {at: Date.now() + minutes * 60000, text: text || "Time is up"}]
        say("Reminder in " + minutes + (minutes === 1 ? " minute" : " minutes"), text)
    }
    Timer {
        interval: 5000; repeat: true; running: root.reminders.length > 0
        onTriggered: {
            const due = root.reminders.filter(r => r.at <= Date.now())
            if (!due.length) return
            root.reminders = root.reminders.filter(r => r.at > Date.now())
            for (const r of due) root.run(["notify-send", "--app-name=Frost Zero", "--urgency=critical", r.text, "Your reminder"])
        }
    }

    // Away from the computer: screensaver, then lock, then the screen goes dark.
    IdleMonitor { enabled: !root.awake; timeout: 150; respectInhibitors: true; onIsIdleChanged: root.saver = isIdle }
    IdleMonitor { enabled: !root.awake; timeout: 300; respectInhibitors: true; onIsIdleChanged: if (isIdle) root.zero("lock", "--idle") }
    IdleMonitor {
        enabled: !root.awake; timeout: 600; respectInhibitors: true
        onIsIdleChanged: root.run(["hyprctl", "dispatch", isIdle ? 'hl.dsp.dpms({ action = "off" })' : 'hl.dsp.dpms({ action = "on" })'])
    }

    Variants {
        model: Quickshell.screens
        Scope {
            id: place
            required property var modelData
            Wallpaper { shell: root; screen: place.modelData }
            Bar { shell: root; menu: menu; screen: place.modelData }
            Screensaver { shell: root; screen: place.modelData }
        }
    }
    Menu { id: menu; shell: root }
    Toasts { shell: root; notes: server.trackedNotifications }
    Osd { shell: root }

    // Once, on the first start.
    Process {
        running: true
        command: ["sh", "-c", 'test -e "$1" || { touch "$1"; sleep 3; notify-send --app-name="Frost Zero" --expire-time=30000 "Welcome to Frost Zero" "Super + Space opens your apps. Super + Alt + Space opens the menu. Super + K shows every key."; }', "sh", root.config + "/welcomed"]
    }
}
