//@ pragma IconTheme oxygen
//@ pragma UseQApplication
// Frost Retro: taskbar, Start menu, desktop icons, gadget and balloons.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

ShellRoot {
    id: root
    property var windows: []
    property string popup: ""          // start, volume, calendar, desktop, run or ""
    property var popupAt: ({x: 0, y: 0})
    property var popupScreen: Quickshell.screens[0]
    readonly property string home: Quickshell.env("HOME")

    function toggle(name, screen, at) {
        popupScreen = screen || popupScreen || Quickshell.screens[0]
        popupAt = at || {x: 0, y: 0}
        popup = popup === name ? "" : name
    }
    function run(command) { popup = ""; Quickshell.execDetached(command) }
    function open(path) { run(["xdg-open", path]) }
    // Reading the list first makes bindings follow it when programs come and go.
    function entry(names) {
        if (!DesktopEntries.applications.values.length) return null
        for (const name of names) {
            const found = DesktopEntries.byId(name)
            if (found) return found
        }
        return null
    }
    function start(app) {
        popup = ""
        if (!app) return
        if (app.runInTerminal) Quickshell.execDetached([Quickshell.env("TERMINAL") || "kitty", "-e", ...app.command])
        else app.execute()
    }
    // Window class → application, for icons and for grouping on the taskbar.
    function appOf(window) {
        if (!DesktopEntries.applications.values.length) return null
        return DesktopEntries.byId(window.app) || DesktopEntries.heuristicLookup(window.app) || DesktopEntries.heuristicLookup(window.kind)
    }
    function icon(name, other) {
        if (name && (name.startsWith("/") || name.startsWith("file:"))) return name.startsWith("/") ? "file://" + name : name
        return Quickshell.iconPath(name || other || "application-x-executable", other || "application-x-executable")
    }
    readonly property var programs: DesktopEntries.applications.values
        .filter(a => !a.noDisplay && a.name && !hidden.includes(a.id))
        .sort((a, b) => a.name.localeCompare(b.name))
    readonly property var hidden: ["foot-server", "footclient", "org.freedesktop.Xwayland", "qv4l2", "qvidcap",
        "org.kde.plasma.emojier", "org.freedesktop.IBus.Setup", "geoclue-where-am-i", "org.quickshell"]

    function tell(action) { link.write(JSON.stringify(action) + "\n"); link.flush() }
    Socket {
        id: link
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/frost-retro.sock"
        connected: true
        onConnectionStateChanged: if (!connected) again.start()
        parser: SplitParser {
            onRead: line => {
                const data = JSON.parse(line)
                if (data.windows) root.windows = data.windows
                switch (data.key) {
                case "start": root.toggle("start"); break
                case "files": root.open(root.home); break
                case "run": root.toggle("run"); break
                case "terminal": root.run(["kitty"]); break
                }
            }
        }
    }
    Timer { id: again; interval: 1000; onTriggered: link.connected = true }

    NotificationServer {
        id: notices
        actionsSupported: true
        bodySupported: true
        imageSupported: true
        onNotification: note => note.tracked = true
    }

    Variants {
        model: Quickshell.screens
        Scope {
            id: place
            required property var modelData
            Desktop { shell: root; screen: place.modelData }
            Taskbar { shell: root; screen: place.modelData }
        }
    }
    Popups { shell: root; screen: root.popupScreen }
    Balloons { shell: root; notes: notices.trackedNotifications; screen: Quickshell.screens[0] }
}
