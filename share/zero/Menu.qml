// One window for everything: apps, settings, themes, Wi-Fi, clipboard. Made for the keyboard.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Networking
import Quickshell.Services.Pipewire

PanelWindow {
    id: menu
    required property var shell
    readonly property var theme: shell.theme
    property var trail: []                // the pages that were opened, the current one last
    readonly property string name: trail.length ? trail[trail.length - 1] : ""
    readonly property var page: pages[name] || pages.main
    readonly property string query: field.text.trim()
    property int chosen: 0
    property var network: null            // the Wi-Fi network that asks for its password
    property string webName: ""

    screen: shell.screen
    visible: trail.length > 0
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "frost-zero-menu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    function toggle(name) { if (visible && menu.name === name) close(); else if (pages[name]) { trail = []; go(name) } }
    function go(name) {
        field.text = ""
        chosen = 0
        trail = [...trail, name]
        if (pages[name].enter) pages[name].enter()
        if (name === "theme" || name === "background" || name === "layout" || name === "scale")
            chosen = Math.max(0, rows.findIndex(r => r.on))
        field.forceActiveFocus()
    }
    // A list that opens or scrolls under a resting pointer must not change the choice.
    property var pointer: null
    function moved(area, event) {
        const at = area.mapToItem(null, event.x, event.y), before = pointer
        pointer = at
        return !!before && Math.abs(before.x - at.x) + Math.abs(before.y - at.y) > 1
    }
    onVisibleChanged: pointer = null
    function back() { if (trail.length > 1) { field.text = ""; trail = trail.slice(0, -1); chosen = 0 } else close() }
    function close() { trail = []; field.text = "" }
    function pick(row) {
        if (!row) return
        if (row.go) return go(row.go)
        if (!row.keep) close()
        if (row.act) row.act()
        else if (row.run) shell.run(row.run)
    }
    function submit() {
        if (page.submit) { const text = field.text; if (text.trim() || page.empty) { if (page.submit(text) !== false) close() } }
        else pick(rows[chosen])
    }

    // ---- searching
    function score(row, words) {
        const name = row.text.toLowerCase(), all = name + " " + (row.find || "").toLowerCase()
        let total = 0
        for (const word of words) {
            if (name.startsWith(word)) total += 6
            else if (name.includes(" " + word)) total += 5
            else if (name.includes(word)) total += 4
            else if (all.includes(word)) total += 2
            else {
                // "fst" finds Frost Store, but only among apps and menus.
                if (row.symbol || row.keys || row.text.length > 40 || !name.split(" ").some(part => part[0] === word[0])) return 0
                let at = -1
                for (const letter of word) { at = name.indexOf(letter, at + 1); if (at < 0) return 0 }
                total += 1
            }
        }
        return total
    }
    readonly property var rows: {
        const list = page.rows ? page.rows() : []
        if (!query || page.submit) return list
        const words = query.toLowerCase().split(/\s+/)
        const found = list.map((row, i) => [score(row, words), row.rank || 0, -i, row]).filter(r => r[0] > 0)
            .sort((a, b) => b[0] - a[0] || b[1] - a[1] || b[2] - a[2]).map(r => r[3])
        const sum = name === "apps" || name === "main" ? calculate(query) : null
        if (sum !== null) found.unshift({glyph: "\uf1ec", text: "= " + sum, hint: "copy", run: ["wl-copy", "--", String(sum)]})
        // The first menu finds what is inside the others, too.
        if (name === "main") for (const inner of ["system", "capture", "toggle", "style", "setup", "install", "learn"])
            found.push(...pages[inner].rows().filter(r => score(r, words) > 1 && !found.some(f => f.text === r.text)).map(r => Object.assign({}, r, {hint: pages[inner].title})))
        if (name === "main") found.push(...appRows().map(r => [score(r, words), r]).filter(r => r[0] > 1).sort((a, b) => b[0] - a[0]).slice(0, 5).map(r => r[1]))
        return found
    }
    onQueryChanged: chosen = 0
    // Only digits and arithmetic reach the evaluator.
    function calculate(text) {
        if (!/^[\d\s.+*\/()%^-]+$/.test(text) || !/\d\s*[+*\/%^-]\s*[\d(.-]/.test(text)) return null
        try {
            const value = Function("return (" + text.replace(/\^/g, "**") + ")")()
            return Number.isFinite(value) ? Math.round(value * 1e10) / 1e10 : null
        } catch (error) { return null }
    }

    // ---- apps, the ones you use most first
    property var used: ({})
    FileView { id: usage; path: menu.shell.config + "/apps.json"; printErrors: false; onLoaded: { try { menu.used = JSON.parse(text()) } catch (error) {} } }
    readonly property var hiddenApps: ["foot-server", "footclient", "qv4l2", "qvidcap", "org.quickshell", "org.freedesktop.Xwayland",
        "org.kde.plasma.emojier", "org.freedesktop.IBus.Setup", "geoclue-where-am-i", "kdesystemsettings", "org.kde.kmenuedit", "org.kde.plasmawindowed", "assistant", "designer", "linguist", "qdbusviewer", "lstopo"]
    function start(app) {
        used[app.id] = (used[app.id] || 0) + 1
        usage.setText(JSON.stringify(used))
        if (app.runInTerminal) shell.run(["kitty", "-e", ...app.command])
        else app.execute()
    }
    function appRows() {
        return DesktopEntries.applications.values.filter(a => !a.noDisplay && a.name && !hiddenApps.includes(a.id))
            .map(a => ({icon: a.icon, text: a.name, hint: a.genericName && a.genericName !== a.name ? a.genericName : "",
                        find: `${a.comment} ${a.id} ${(a.keywords || []).join(" ")}`, rank: used[a.id] || 0, act: () => start(a)}))
            .sort((a, b) => b.rank - a.rank || a.text.localeCompare(b.text))
    }
    function sum(list) { return list.map(([glyph, text, more]) => Object.assign({glyph: glyph, text: text}, more)) }
    function edit(file) { shell.terminal('f="$1"; mkdir -p "${f%/*}"; exec ${EDITOR:-nano} "$f"'.replace("$1", file), "Edit") }

    // ---- live data for some pages
    property var binds: []
    property var clips: []
    property var emoji: []
    property var web: []
    Process {
        id: readBinds
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                const names = {1: "Shift", 4: "Ctrl", 8: "Alt", 64: "Super"}, seen = new Set()
                const nice = {period: ".", comma: ",", BackSpace: "Backspace", Escape: "Esc", "mouse:272": "Left button", "mouse:273": "Right button",
                              mouse_down: "Scroll down", mouse_up: "Scroll up", left: "←", right: "→", up: "↑", down: "↓"}
                menu.binds = JSON.parse(text).filter(b => b.description && !b.key.startsWith("XF86")).map(b => {
                    const keys = [64, 4, 8, 1].filter(m => b.modmask & m).map(m => names[m]).concat(nice[b.key] || b.key)
                    return {text: b.description, keys: keys.join(" + "), find: keys.join(" "), keep: true}
                }).filter(b => !seen.has(b.keys + b.text) && seen.add(b.keys + b.text))
            }
        }
    }
    FileView { id: clipFile; path: menu.shell.runtime + "/clipboard.json"; printErrors: false; onLoaded: { try { menu.clips = JSON.parse(text()) } catch (error) {} } }
    FileView { id: emojiFile; printErrors: false; onLoaded: menu.emoji = JSON.parse(text()) }
    Process {
        id: readWeb
        command: ["sh", "-c", 'cd "${XDG_DATA_HOME:-$HOME/.local/share}/applications" 2>/dev/null && grep -H -m1 "^Name=" frost-web-*.desktop 2>/dev/null']
        stdout: StdioCollector { onStreamFinished: menu.web = text.split("\n").filter(l => l).map(l => l.slice(l.indexOf("Name=") + 5)) }
    }
    readonly property var wifiCard: Networking.devices.values.find(d => d.type === DeviceType.Wifi) || null
    Binding { when: !!menu.wifiCard; target: menu.wifiCard; property: "scannerEnabled"; value: menu.name === "wifi" }
    PwObjectTracker { objects: Pipewire.nodes.values.filter(n => !n.isStream && n.audio) }

    function browse(address) { return {run: ["frost-zero", "open", address]} }
    function toggled(name) { return {on: !!shell.settings[name], keep: true, act: () => shell.zero("toggle", name)} }
    readonly property var pages: ({
        main: {title: "Frost", width: 320, rows: () => sum([
            ["\uf135", "Apps", {go: "apps", hint: "Super Space"}],
            ["\uf030", "Capture", {go: "capture", find: "screenshot record colour"}],
            ["\uf205", "Switches", {go: "toggle", find: "toggle night light gaps bar"}],
            ["\uf1fc", "Style", {go: "style", find: "theme background look"}],
            ["\uf013", "Settings", {go: "setup", find: "wifi audio display keyboard"}],
            ["\uf019", "Install", {go: "install", find: "add"}],
            ["\uf1f8", "Remove", {go: "remove", find: "uninstall"}],
            ["\uf021", "Update", {run: ["/usr/lib/frost/update-manager"]}],
            ["\uf02d", "Learn", {go: "learn", find: "help keys"}],
            ["\uf05a", "About", {act: () => shell.terminal("command -v fastfetch >/dev/null && fastfetch; read -rsn1", "About")}],
            ["\uf011", "System", {go: "system", find: "lock shut down restart log out"}]])},
        apps: {title: "Apps", width: 560, hint: "Search, or type 12*7", rows: () => appRows()},
        capture: {title: "Capture", width: 340, rows: () => sum([
            ["\uf125", "Area", {run: ["frost-zero", "shot", "region"], hint: "Print"}],
            ["\uf2d0", "Window", {run: ["frost-zero", "shot", "window"], hint: "Ctrl Print"}],
            ["\uf108", "Screen", {run: ["frost-zero", "shot", "screen"], hint: "Shift Print"}],
            shell.recording ? ["\uf04d", "Stop recording", {run: ["frost-zero", "record", "stop"], hint: "Super Shift R"}]
                            : ["\uf03d", "Record the screen", {run: ["frost-zero", "record", "screen"], hint: "Super Shift R"}],
            ...(shell.recording ? [] : [["\uf03d", "Record an area", {run: ["frost-zero", "record", "region"]}]]),
            ["\uf1fb", "Pick a colour", {run: ["frost-zero", "pick"], hint: "Super Print"}]])},
        toggle: {title: "Switches", width: 360, rows: () => sum([
            ["\uf186", "Night light", toggled("night")],
            ["\uf1f6", "Do not disturb", {on: shell.quiet, keep: true, act: () => shell.quiet = !shell.quiet}],
            ["\uf0f4", "Stay awake", {on: shell.awake, keep: true, act: () => shell.awake = !shell.awake, find: "idle lock screensaver"}],
            ["\uf2d1", "Top bar", toggled("bar")],
            ["\uf009", "Gaps", toggled("gaps")],
            ["\uf096", "Round corners", toggled("round")],
            ["\uf042", "Transparency", toggled("opacity")]])},
        style: {title: "Style", width: 320, rows: () => sum([
            ["\uf1fc", "Theme", {go: "theme", hint: "Super T"}],
            ["\uf03e", "Background", {go: "background", hint: "Super W"}],
            ["\uf205", "Switches", {go: "toggle", hint: "Super O"}],
            ["\uf2dc", "Screensaver", {act: () => shell.saver = true}],
            ["\uf07c", "Your backgrounds", {run: ["xdg-open", shell.config + "/backgrounds"]}],
            ["\uf044", "Screensaver text", {act: () => edit(shell.config + "/logo.txt")}]])},
        theme: {title: "Theme", width: 860, grid: true, rows: () => (shell.state.themes || []).map(t => ({
            text: t.name, picture: t.backgrounds[0], palette: [t.bg, t.panel, t.fg, t.accent, t.accent2, t.red, t.yellow, t.green, t.cyan],
            on: t.slug === shell.theme.slug, keep: true, act: () => shell.zero("theme", t.slug)}))},
        background: {title: "Background", width: 860, grid: true, rows: () => [...(shell.theme.backgrounds || []), ...(shell.state.own || [])].map(path => ({
            text: path.split("/").pop().replace(/\.\w+$/, "").replace(shell.theme.slug + "-", "").replace(/^./, c => c.toUpperCase()), picture: path, on: path === shell.state.background, keep: true, act: () => shell.zero("background", path)}))},
        setup: {title: "Settings", width: 340, rows: () => sum([
            ["\uf028", "Sound", {go: "audio"}],
            ["\uf1eb", "Wi-Fi", {go: "wifi", find: "network internet"}],
            ["\uf108", "Display size", {go: "scale", find: "scale monitor"}],
            ["\uf11c", "Keyboard layout", {go: "layout", find: "language"}],
            ["\uf0e0", "Reminder", {go: "reminder", find: "timer"}],
            ["\uf044", "Hyprland", {act: () => edit(shell.config + "/hyprland.lua"), hint: "edit"}],
            ["\uf120", "Terminal", {act: () => edit(shell.config + "/kitty.conf"), hint: "edit"}],
            ["\uf0ad", "Network details", {act: () => shell.terminal("exec nmtui", "Network")}]])},
        audio: {title: "Sound", width: 520, rows: () => {
            const nodes = Pipewire.nodes.values.filter(n => !n.isStream && n.audio), name = n => n.description || n.nickname || n.name
            return [...nodes.filter(n => n.isSink).map(n => ({glyph: "\uf028", text: name(n), on: n === Pipewire.defaultAudioSink, keep: true, act: () => Pipewire.preferredDefaultAudioSink = n})),
                    ...nodes.filter(n => !n.isSink).map(n => ({glyph: "\uf130", text: name(n), on: n === Pipewire.defaultAudioSource, keep: true, act: () => Pipewire.preferredDefaultAudioSource = n}))]
        }, none: "No sound devices"},
        wifi: {title: "Wi-Fi", width: 420, rows: () => {
            if (!menu.wifiCard) return []
            const list = [...menu.wifiCard.networks.values].filter(n => n.name).sort((a, b) => b.connected - a.connected || b.signalStrength - a.signalStrength)
            return [{glyph: "\uf011", text: Networking.wifiEnabled ? "Turn Wi-Fi off" : "Turn Wi-Fi on", keep: true, act: () => Networking.wifiEnabled = !Networking.wifiEnabled},
                ...list.map(n => ({glyph: "\uf1eb", text: n.name, on: n.connected, keep: true,
                    hint: n.stateChanging ? "connecting" : (n.known ? "saved  " : "") + Math.round(n.signalStrength * 100) + "%",
                    act: () => {
                        if (n.connected) n.disconnect()
                        else if (n.known || n.security === WifiSecurityType.Open) n.connect()
                        else { menu.network = n; menu.go("password") }
                    }}))]
        }, none: "This computer has no Wi-Fi"},
        password: {title: "Password for " + (menu.network ? menu.network.name : ""), width: 420, secret: true, submit: text => { if (menu.network) menu.network.connectWithPsk(text) }},
        scale: {title: "Display size", width: 320, rows: () => [["auto", "Automatic"], ["1", "100%"], ["1.25", "125%"], ["1.5", "150%"], ["1.75", "175%"], ["2", "200%"], ["3", "300%"]]
            .map(([value, text]) => ({glyph: "\uf108", text: text, on: shell.settings.scale === value, keep: true, act: () => shell.zero("set", "scale", value)}))},
        layout: {title: "Keyboard layout", width: 360, hint: "Alt + Shift switches between two", rows: () => [["us", "English"], ["pl", "Polish"], ["us,pl", "English and Polish"], ["gb", "English, UK"], ["de", "German"], ["fr", "French"],
            ["es", "Spanish"], ["it", "Italian"], ["pt", "Portuguese"], ["br", "Portuguese, Brazil"], ["cz", "Czech"], ["sk", "Slovak"], ["ua", "Ukrainian"], ["us,ua", "English and Ukrainian"], ["us,ru", "English and Russian"], ["se", "Swedish"], ["no", "Norwegian"], ["dk", "Danish"], ["fi", "Finnish"], ["hu", "Hungarian"], ["ro", "Romanian"], ["tr", "Turkish"], ["jp", "Japanese"]]
            .map(([value, text]) => ({glyph: "\uf11c", text: text, hint: value, on: shell.settings.layout === value, keep: true, act: () => shell.zero("set", "layout", value)}))},
        reminder: {title: "Remind me in … minutes", width: 420, hint: "10 tea is ready", submit: text => {
            const found = text.trim().match(/^(\d{1,4})\s*(.*)$/)
            if (!found || +found[1] < 1) return false
            shell.remind(+found[1], found[2])
        }, rows: () => shell.reminders.map(r => ({glyph: "\uf252", text: r.text, hint: Qt.formatTime(new Date(r.at), "HH:mm"), keep: true}))},
        install: {title: "Install", width: 340, rows: () => sum([
            ["\uf07a", "App or package", {run: ["frost-store"], hint: "Frost Store"}],
            ["\uf0ac", "Web app", {go: "webname"}],
            ["\uf108", "Another desktop", {run: ["frost-store", "--desktops"]}],
            ["\uf269", "Web browser", {run: ["frost-store", "web browser"]}],
            ["\uf11b", "Games", {run: ["frost-store", "steam"]}],
            ["\uf121", "Code editor", {run: ["frost-store", "code editor"]}]])},
        webname: {title: "Name of the web app", width: 420, hint: "YouTube", submit: text => { menu.webName = text.trim(); menu.go("webaddress"); return false }},
        webaddress: {title: "Address of " + menu.webName, width: 420, hint: "youtube.com", submit: text => shell.zero("webapp", menu.webName, text.trim())},
        remove: {title: "Remove", width: 340, rows: () => sum([
            ["\uf07a", "App or package", {run: ["frost-store", "--installed"], hint: "Frost Store"}],
            ["\uf0ac", "Web app", {go: "webremove"}]])},
        webremove: {title: "Remove a web app", width: 360, enter: () => readWeb.running = true, none: "There are no web apps", rows: () => menu.web.map(name => ({glyph: "\uf0ac", text: name, act: () => shell.zero("webapp", "--remove", name)}))},
        learn: {title: "Learn", width: 340, rows: () => sum([
            ["\uf11c", "Keys", {go: "keys", hint: "Super K"}],
            ["\uf2dc", "Frost Linux", browse("https://linux.top1frost.pl")],
            ["\uf2d2", "Hyprland", browse("https://wiki.hypr.land")],
            ["\uf02d", "Arch Wiki", browse("https://wiki.archlinux.org")],
            ["\uf120", "Bash", browse("https://devhints.io/bash")]])},
        keys: {title: "Keys", width: 640, enter: () => readBinds.running = true, rows: () => menu.binds},
        clipboard: {title: "Clipboard", width: 620, enter: () => clipFile.reload(), none: "Nothing was copied yet", rows: () => menu.clips.map(text => ({
            glyph: "\uf0ea", text: text.trim().replace(/\s+/g, " ").slice(0, 200), run: ["wl-copy", "--", text]}))},
        emoji: {title: "Emoji", width: 480, enter: () => { if (!emojiFile.path) emojiFile.path = Quickshell.shellPath("emoji.json") }, rows: () => menu.emoji.map(e => ({symbol: e[0], text: e[1], run: ["wl-copy", "--", e[0]], hint: ""}))},
        windows: {title: "Windows", width: 620, enter: () => Hyprland.refreshToplevels(), none: "No windows are open", rows: () => Hyprland.toplevels.values.filter(w => w.workspace).map(w => {
            const kind = w.wayland && w.wayland.appId || w.lastIpcObject.class || "", app = DesktopEntries.applications.values.find(a => a.id === kind || a.startupClass === kind) || (kind ? DesktopEntries.heuristicLookup(kind) : null)
            return {icon: app ? app.icon : "application-x-executable", text: w.title || kind, find: kind, hint: w.workspace.id > 0 ? "" + w.workspace.id : "hidden",
                    act: () => shell.hypr('hl.dsp.focus({ window = "address:0x' + w.address + '" })')}
        })},
        system: {title: "System", width: 300, rows: () => sum([
            ["\uf023", "Lock", {run: ["frost-zero", "lock"], hint: "Super L"}],
            ["\uf2dc", "Screensaver", {act: () => shell.saver = true}],
            ["\uf186", "Suspend", {run: ["sh", "-c", "frost-zero lock & sleep 1; loginctl suspend"], find: "sleep"}],
            ["\uf08b", "Log out", {go: "logout"}],
            ["\uf01e", "Restart", {go: "restart", find: "reboot"}],
            ["\uf011", "Shut down", {go: "poweroff", find: "power off"}]])},
        logout: {title: "Log out?", width: 300, rows: () => sum([["\uf08b", "Log out", {act: () => shell.hypr("hl.dsp.exit()")}], ["\uf00d", "Stay", {}]])},
        restart: {title: "Restart?", width: 300, rows: () => sum([["\uf01e", "Restart", {run: ["loginctl", "reboot"]}], ["\uf00d", "Stay", {}]])},
        poweroff: {title: "Shut down?", width: 300, rows: () => sum([["\uf011", "Shut down", {run: ["loginctl", "poweroff"]}], ["\uf00d", "Stay", {}]])}
    })

    MouseArea { anchors.fill: parent; onPressed: menu.close() }
    Rectangle {
        id: box
        readonly property bool grid: !!menu.page.grid
        readonly property int line: 34
        readonly property int most: Math.min(menu.height * (grid ? .74 : .62), grid ? 660 : 510)
        width: Math.min(menu.width - 40, menu.page.width)
        height: head.height + 14 + (list.visible ? list.height + 6 : 0) + (cards.visible ? cards.height + 6 : 0) + (none.visible ? 40 : 0)
        anchors.horizontalCenter: parent.horizontalCenter
        // The box keeps its top edge while the list gets shorter.
        y: Math.round((menu.height - Math.min(most + 60, grid ? 700 : (menu.page.rows ? menu.page.rows().length : 0) * line + 60)) * .42)
        radius: menu.shell.corner
        color: menu.shell.tint(menu.theme.bg, .96); border { width: 2; color: menu.theme.accent }
        MouseArea { anchors.fill: parent }

        Item {
            id: head
            x: 16; y: 6; width: parent.width - 32; height: 42
            Glyph { id: sign; shell: menu.shell; height: parent.height; width: 16; text: menu.trail.length > 1 ? "\uf104" : "\uf105"; color: menu.theme.accent
                MouseArea { anchors.fill: parent; onClicked: menu.back() } }
            TextInput {
                id: field
                anchors { left: sign.right; leftMargin: 10; right: parent.right }
                height: parent.height; verticalAlignment: TextInput.AlignVCenter; clip: true; focus: true
                color: menu.theme.fg; selectionColor: menu.theme.accent; selectedTextColor: menu.theme.bg
                font { family: menu.shell.font; pixelSize: 14 }
                echoMode: menu.page.secret ? TextInput.Password : TextInput.Normal
                Words { shell: menu.shell; visible: !field.text; anchors.fill: parent; font.pixelSize: 14; color: menu.theme.muted; text: menu.page.title + (menu.page.hint ? "   " + menu.page.hint : "…") }
                onAccepted: menu.submit()
                Keys.onPressed: event => {
                    const count = menu.rows.length, across = box.grid ? cards.columns : 1
                    const move = step => { if (count) menu.chosen = box.grid ? Math.max(0, Math.min(count - 1, menu.chosen + step)) : (menu.chosen + step + count) % count }
                    const ctrl = event.modifiers & Qt.ControlModifier
                    if (event.key === Qt.Key_Escape) menu.close()
                    else if (event.key === Qt.Key_Down || ctrl && (event.key === Qt.Key_J || event.key === Qt.Key_N)) move(across)
                    else if (event.key === Qt.Key_Up || ctrl && (event.key === Qt.Key_K || event.key === Qt.Key_P)) move(-across)
                    else if (event.key === Qt.Key_Tab) move(1)
                    else if (event.key === Qt.Key_Backtab) move(-1)
                    else if (event.key === Qt.Key_PageDown) menu.chosen = Math.min(count - 1, menu.chosen + 10 * across)
                    else if (event.key === Qt.Key_PageUp) menu.chosen = Math.max(0, menu.chosen - 10 * across)
                    else if (box.grid && !field.text && event.key === Qt.Key_Right) move(1)
                    else if (box.grid && !field.text && event.key === Qt.Key_Left) move(-1)
                    else if (!field.text && event.key === Qt.Key_Right && menu.rows[menu.chosen] && menu.rows[menu.chosen].go) menu.pick(menu.rows[menu.chosen])
                    else if (!field.text && (event.key === Qt.Key_Left || event.key === Qt.Key_Backspace)) { if (menu.trail.length > 1) menu.back() }
                    else return
                    event.accepted = true
                }
            }
            Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 1; color: menu.theme.muted; opacity: .35; visible: list.visible || cards.visible || none.visible }
        }
        Words { id: none; shell: menu.shell; visible: !menu.rows.length && !menu.page.submit; x: 42; y: head.height + 14; height: 28; color: menu.theme.muted; text: menu.query ? "Nothing found" : menu.page.none || "Loading" }

        ListView {
            id: list
            visible: !box.grid && menu.rows.length > 0
            x: 8; y: head.height + 12; width: parent.width - 16
            height: Math.min(box.most, menu.rows.length * box.line)
            clip: true; boundsBehavior: Flickable.StopAtBounds
            model: visible ? menu.rows : []
            currentIndex: menu.chosen
            highlightMoveDuration: 0; highlightRangeMode: ListView.ApplyRange; preferredHighlightBegin: box.line; preferredHighlightEnd: height - box.line
            delegate: Item {
                id: row
                required property var modelData
                required property int index
                readonly property bool here: index === menu.chosen
                readonly property color ink: here ? menu.theme.accent : menu.theme.fg
                width: list.width; height: box.line
                Rectangle { anchors.fill: parent; radius: menu.shell.corner / 2; color: menu.theme.accent; opacity: row.here ? .13 : 0 }
                Rectangle { width: 2; height: parent.height; color: menu.theme.accent; visible: row.here }
                Glyph { shell: menu.shell; visible: !!row.modelData.glyph; x: 10; width: 20; height: parent.height; text: row.modelData.glyph || ""; color: row.ink; font.pixelSize: 14 }
                Text { visible: !!row.modelData.symbol; x: 9; height: parent.height; verticalAlignment: Text.AlignVCenter; text: row.modelData.symbol || ""; font { family: "Noto Color Emoji"; pixelSize: 17 } }
                IconImage {
                    visible: !!row.modelData.icon; x: 10; anchors.verticalCenter: parent.verticalCenter; implicitSize: 20; asynchronous: true
                    source: { const i = row.modelData.icon; return !i ? "" : i.startsWith("/") ? "file://" + i : Quickshell.iconPath(i, "application-x-executable") }
                }
                Words {
                    id: right
                    shell: menu.shell; anchors { right: parent.right; rightMargin: 12 } height: parent.height
                    width: Math.min(implicitWidth, row.width * .5)
                    text: row.modelData.keys || (row.modelData.on !== undefined && !row.modelData.hint ? (row.modelData.on ? "\u25cf" : "\u25cb") : (row.modelData.on ? "\u25cf  " : "") + (row.modelData.hint || ""))
                    color: row.modelData.keys ? menu.theme.accent2 : row.modelData.on ? menu.theme.accent : menu.theme.muted
                }
                Words {
                    shell: menu.shell; font.pixelSize: 13; height: parent.height; color: row.ink
                    anchors { left: parent.left; leftMargin: row.modelData.glyph || row.modelData.icon || row.modelData.symbol ? 42 : 14; right: right.left; rightMargin: 12 }
                    text: row.modelData.text
                }
                MouseArea { anchors.fill: parent; hoverEnabled: true; onPositionChanged: event => { if (menu.moved(this, event)) menu.chosen = row.index } onClicked: { menu.chosen = row.index; menu.pick(row.modelData) } }
            }
        }

        GridView {
            id: cards
            readonly property int columns: Math.max(1, Math.floor(width / 206))
            visible: box.grid && menu.rows.length > 0
            x: 10; y: head.height + 14; width: parent.width - 20
            height: Math.min(box.most, Math.ceil(menu.rows.length / columns) * cellHeight)
            cellWidth: Math.floor(width / columns); cellHeight: Math.round(cellWidth * .5625) + (menu.name === "theme" ? 44 : 30)
            clip: true; boundsBehavior: Flickable.StopAtBounds
            model: visible ? menu.rows : []
            currentIndex: menu.chosen
            highlightMoveDuration: 0
            delegate: Item {
                id: card
                required property var modelData
                required property int index
                readonly property bool here: index === menu.chosen
                width: cards.cellWidth; height: cards.cellHeight
                Rectangle {
                    anchors { fill: parent; margins: 4 }
                    radius: menu.shell.corner / 2
                    color: menu.theme.panel; border { width: 2; color: card.here ? menu.theme.accent : "transparent" }
                    Image {
                        id: shot
                        x: 2; y: 2; width: parent.width - 4; height: Math.round(cards.cellWidth * .5625) - 8
                        source: "file://" + encodeURI(card.modelData.picture); sourceSize: Qt.size(400, 226); fillMode: Image.PreserveAspectCrop; asynchronous: true
                    }
                    Row {
                        visible: !!card.modelData.palette; x: 2; anchors.top: shot.bottom
                        Repeater { model: card.modelData.palette || []; Rectangle { required property string modelData; width: shot.width / 9; height: 10; color: modelData } }
                    }
                    Words {
                        shell: menu.shell; anchors { bottom: parent.bottom; bottomMargin: 5; left: parent.left; right: parent.right; leftMargin: 8; rightMargin: 8 }
                        text: (card.modelData.on ? "\u25cf " : "") + card.modelData.text; color: card.here || card.modelData.on ? menu.theme.accent : menu.theme.fg
                    }
                }
                MouseArea { anchors.fill: parent; hoverEnabled: true; onPositionChanged: event => { if (menu.moved(this, event)) menu.chosen = card.index } onClicked: { menu.chosen = card.index; menu.pick(card.modelData) } }
            }
        }
    }
}
